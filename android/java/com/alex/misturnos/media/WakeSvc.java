package com.alex.misturnos.media;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.media.AudioAttributes;
import android.media.AudioFocusRequest;
import android.media.AudioManager;
import android.media.MediaPlayer;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.os.PowerManager;
import android.os.VibrationEffect;
import android.os.Vibrator;
import androidx.media3.common.MediaItem;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.exoplayer.ExoPlayer;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONObject;

/**
 * El despertador sonando. Usa el volumen de alarma (suena aunque el móvil esté en silencio) y siempre suena algo:
 * si la emisora, el canal o la canción no arrancan, prueba la señal siguiente y, si no hay, el tono de la app.
 */
public class WakeSvc extends Service {
    static final String FIRE = "f", STOP = "s", SNOOZE = "z", KEEP = "k";
    static final int NID = 7001;
    static final String CH = "despertador";
    static JSONObject now;
    static ExoPlayer player;
    static String notice = "";
    static Runnable changed;

    private final Handler h = new Handler(Looper.getMainLooper());
    private PowerManager.WakeLock wl;
    private MediaPlayer last;
    private Vibrator vib;
    private AudioFocusRequest focus;
    private int prevVol = -1, at;
    private List<String> urls = new ArrayList<>();
    private boolean tone, ok;
    private float vol = 1f;
    private long t0;

    @Override public IBinder onBind(Intent i) { return null; }

    @Override public int onStartCommand(Intent i, int f, int id) {
        String a = i == null ? null : i.getAction();
        if (FIRE.equals(a)) {
            JSONObject o;
            try { o = new JSONObject(i.getStringExtra("a")); } catch (Exception e) { o = new JSONObject(); }
            boolean busy = now != null;
            if (!busy) now = o;
            front();
            if (!busy) start(o);
        } else if (now == null) stopSelf();
        else if (STOP.equals(a)) end();
        else if (SNOOZE.equals(a)) { Wake.snooze(this, now, Math.max(1, now.optInt("snz", 10))); end(); }
        else if (KEEP.equals(a)) keep();
        return START_NOT_STICKY;
    }

    private PendingIntent act(String a, int rc) {
        return PendingIntent.getService(this, rc, new Intent(this, WakeSvc.class).setAction(a), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private void front() {
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        Notification.Builder b;
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel ch = new NotificationChannel(CH, "Despertador", NotificationManager.IMPORTANCE_HIGH);
            ch.setSound(null, null);
            ch.enableVibration(false);
            ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
            nm.createNotificationChannel(ch);
            b = new Notification.Builder(this, CH);
        } else b = new Notification.Builder(this).setPriority(Notification.PRIORITY_MAX);
        PendingIntent full = PendingIntent.getActivity(this, 72, new Intent(this, WakeAct.class)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_USER_ACTION), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        int ic = getResources().getIdentifier("ic_launcher", "mipmap", getPackageName());
        b.setSmallIcon(android.R.drawable.ic_lock_idle_alarm).setLargeIcon(android.graphics.drawable.Icon.createWithResource(this, ic))
                .setContentTitle(now.optString("title", "Despertador")).setContentText(now.optString("sub"))
                .setCategory(Notification.CATEGORY_ALARM).setVisibility(Notification.VISIBILITY_PUBLIC).setOngoing(true)
                .setContentIntent(full).setFullScreenIntent(full, true)
                .addAction(new Notification.Action.Builder(null, "Posponer " + now.optInt("snz", 10) + " min", act(SNOOZE, 73)).build())
                .addAction(new Notification.Action.Builder(null, "Parar", act(STOP, 74)).build());
        if (Build.VERSION.SDK_INT >= 29) startForeground(NID, b.build(), ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        else startForeground(NID, b.build());
    }

    private void start(JSONObject o) {
        t0 = System.currentTimeMillis();
        notice = "";
        wl = ((PowerManager) getSystemService(POWER_SERVICE)).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "misturnos:despertador");
        wl.acquire(40 * 60000L);
        PlaySvc.halt(this);
        try {
            AudioManager am = (AudioManager) getSystemService(AUDIO_SERVICE);
            int max = am.getStreamMaxVolume(AudioManager.STREAM_ALARM);
            prevVol = am.getStreamVolume(AudioManager.STREAM_ALARM);
            am.setStreamVolume(AudioManager.STREAM_ALARM, Math.max(1, Math.round(max * o.optInt("vol", 80) / 100f)), 0);
            if (Build.VERSION.SDK_INT >= 26) {
                focus = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT).setAudioAttributes(attrs()).build();
                am.requestAudioFocus(focus);
            }
        } catch (Exception e) { /* se queda el volumen que hubiera */ }
        if (o.optBoolean("vib", true)) vibrate();
        JSONObject src = o.optJSONObject("src");
        String k = src == null ? "tono" : src.optString("k", "tono");
        urls = Src.urls(src);
        boolean net = k.equals("radio") || k.equals("tv");
        if (net && !Src.online(this)) { notice = "Sin internet: suena el tono"; urls.clear(); }
        player = Src.player(this, src, true);
        player.addListener(new Player.Listener() {
            @Override public void onPlayerError(PlaybackException e) { fail(); }
            @Override public void onIsPlayingChanged(boolean p) { if (p) { ok = true; h.removeCallbacks(dog); fire(); } else if (player != null && player.getPlaybackState() == Player.STATE_BUFFERING) guard(); }
        });
        if (o.optBoolean("ramp", true)) { vol = .12f; h.postDelayed(ramp, 1000); }
        player.setVolume(vol);
        if (urls.isEmpty()) tone();
        else if (k.equals("mus")) {
            List<MediaItem> l = new ArrayList<>();
            for (String u : urls) l.add(Src.item(u));
            player.setMediaItems(l);
            player.setShuffleModeEnabled(l.size() > 1);
            if (l.size() > 1) player.seekToDefaultPosition((int) (Math.random() * l.size()));
            player.setRepeatMode(Player.REPEAT_MODE_ALL);
            go();
        } else {
            player.setRepeatMode(net ? Player.REPEAT_MODE_OFF : Player.REPEAT_MODE_ONE);
            player.setMediaItem(Src.item(urls.get(0)));
            go();
        }
        h.postDelayed(limit, 30 * 60000L);
        try { startActivity(new Intent(this, WakeAct.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_USER_ACTION)); } catch (Exception e) { /* lo abre la notificación */ }
    }

    private void go() { player.prepare(); player.play(); guard(); }
    private void guard() { h.removeCallbacks(dog); h.postDelayed(dog, 12000); }
    private final Runnable dog = this::fail;
    private final Runnable limit = this::end;
    private final Runnable ramp = new Runnable() {
        @Override public void run() {
            if (now == null) return;
            vol = Math.min(1f, vol + .04f);
            if (player != null) player.setVolume(vol);
            if (last != null) last.setVolume(vol, vol);
            if (vol < 1f) h.postDelayed(this, 1500);
        }
    };

    /** La señal no va: la siguiente, y si no quedan, el tono de la app; y si tampoco, el del móvil. */
    private void fail() {
        if (now == null) return;
        h.removeCallbacks(dog);
        JSONObject src = now.optJSONObject("src");
        boolean mus = src != null && src.optString("k").equals("mus");
        if (!tone && !mus && ++at < urls.size()) { player.setMediaItem(Src.item(urls.get(at))); go(); return; }
        if (!tone) { notice = "No ha respondido: suena el tono"; tone(); return; }
        sys();
    }

    private void tone() {
        tone = true;
        player.setShuffleModeEnabled(false);
        player.setRepeatMode(Player.REPEAT_MODE_ONE);
        player.setMediaItem(Src.item(Src.TONO));
        go();
        fire();
    }

    private void sys() {
        if (last != null) return;
        try {
            Uri u = RingtoneManager.getActualDefaultRingtoneUri(this, RingtoneManager.TYPE_ALARM);
            if (u == null) u = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE);
            last = new MediaPlayer();
            last.setAudioAttributes(attrs());
            last.setDataSource(this, u);
            last.setLooping(true);
            last.prepare();
            last.start();
        } catch (Exception e) { last = null; vibrate(); }
    }

    private static AudioAttributes attrs() {
        return new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build();
    }

    private void vibrate() {
        try {
            vib = (Vibrator) getSystemService(VIBRATOR_SERVICE);
            long[] p = {0, 500, 900, 500, 1600};
            if (Build.VERSION.SDK_INT >= 26) vib.vibrate(VibrationEffect.createWaveform(p, 0), attrs()); else vib.vibrate(p, 0, attrs());
        } catch (Exception e) { /* sin vibración */ }
    }

    private static void fire() { if (changed != null) changed.run(); }

    /** «Seguir escuchando»: deja de ser alarma y sigue como radio o como tele. */
    private void keep() {
        JSONObject src = now.optJSONObject("src");
        end();
        if (src == null) return;
        if (src.optString("k").equals("radio")) PlaySvc.play(this, src.toString());
        else if (src.optString("k").equals("tv")) startActivity(new Intent(this, TvAct.class).putExtra("c", src.toString()).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
    }

    private void end() {
        h.removeCallbacksAndMessages(null);
        now = null;
        if (player != null) { player.release(); player = null; }
        if (last != null) { try { last.release(); } catch (Exception e) { /* ya */ } last = null; }
        if (vib != null) vib.cancel();
        try {
            AudioManager am = (AudioManager) getSystemService(AUDIO_SERVICE);
            if (prevVol >= 0) am.setStreamVolume(AudioManager.STREAM_ALARM, prevVol, 0);
            if (focus != null && Build.VERSION.SDK_INT >= 26) am.abandonAudioFocusRequest(focus);
        } catch (Exception e) { /* nada */ }
        if (wl != null && wl.isHeld()) wl.release();
        fire();
        stopForeground(true);
        stopSelf();
    }

    static void send(Context c, String a) { c.startService(new Intent(c, WakeSvc.class).setAction(a)); }
    @Override public void onDestroy() { if (now != null) end(); super.onDestroy(); }
}
