package com.alex.misturnos.media;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ServiceInfo;
import android.graphics.drawable.Icon;
import android.media.MediaMetadata;
import android.media.session.MediaSession;
import android.media.session.PlaybackState;
import android.os.Build;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.exoplayer.ExoPlayer;
import java.util.ArrayList;
import java.util.List;
import org.json.JSONObject;

/** La radio: sigue sonando con la app cerrada o la pantalla apagada, con sus controles en la notificación. */
public class PlaySvc extends Service {
    static final String PLAY = "p", TOGGLE = "t", STOP = "s", TIMER = "m";
    static final String CH = "radio";
    static JSONObject src;
    static String title = "", state = "off";
    static long offAt;
    static Runnable changed;

    private final Handler h = new Handler(Looper.getMainLooper());
    private ExoPlayer p;
    private MediaSession ms;
    private List<String> urls = new ArrayList<>();
    private int at;

    static void play(Context c, String json) {
        Intent i = new Intent(c, PlaySvc.class).setAction(PLAY).putExtra("s", json);
        if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i);
    }
    static void cmd(Context c, String a, int min) { if (src != null) c.startService(new Intent(c, PlaySvc.class).setAction(a).putExtra("min", min)); }
    static void halt(Context c) { cmd(c, STOP, 0); }

    static JSONObject info() {
        JSONObject o = new JSONObject();
        try {
            o.put("st", state).put("song", title).put("off", offAt);
            if (src != null) o.put("id", src.optString("id")).put("name", src.optString("name"));
        } catch (Exception e) { /* nada */ }
        return o;
    }

    @Override public IBinder onBind(Intent i) { return null; }

    @Override public int onStartCommand(Intent i, int f, int id) {
        String a = i == null ? null : i.getAction();
        if (PLAY.equals(a)) {
            try { src = new JSONObject(i.getStringExtra("s")); } catch (Exception e) { src = new JSONObject(); }
            title = ""; at = 0; urls = Src.urls(src); state = "load";
            session();
            front();
            if (p != null) p.release();
            p = Src.player(this, src, false);
            p.setHandleAudioBecomingNoisy(true);
            p.addListener(new Player.Listener() {
                @Override public void onPlayerError(PlaybackException e) { next(); }
                @Override public void onIsPlayingChanged(boolean on) { h.removeCallbacks(dog); sync(); }
                @Override public void onPlaybackStateChanged(int s) { sync(); }
                @Override public void onMediaMetadataChanged(androidx.media3.common.MediaMetadata m) { title = m.title == null ? "" : m.title.toString().trim(); sync(); }
            });
            at = -1;
            next();
        } else if (src == null || p == null) stopSelf();
        else if (TOGGLE.equals(a)) {
            if (state.equals("err")) { at = -1; next(); }
            else if (p.getPlayWhenReady()) p.pause();
            else { p.seekToDefaultPosition(); p.prepare(); p.play(); }
            sync();
        } else if (TIMER.equals(a)) {
            int m = i.getIntExtra("min", 0);
            h.removeCallbacks(off);
            offAt = m > 0 ? System.currentTimeMillis() + m * 60000L : 0;
            if (m > 0) h.postDelayed(off, m * 60000L);
            sync();
        } else if (STOP.equals(a)) end();
        return START_NOT_STICKY;
    }

    private final Runnable off = this::end;
    private final Runnable dog = this::next;

    private void next() {
        h.removeCallbacks(dog);
        if (p == null) return;
        if (++at >= urls.size()) { state = "err"; p.stop(); note(); fire(); return; }
        p.setMediaItem(Src.item(urls.get(at)));
        p.prepare();
        p.play();
        h.postDelayed(dog, 15000);
    }

    private void sync() {
        if (p == null) return;
        if (!state.equals("err") || p.isPlaying()) state = p.isPlaying() ? "play" : p.getPlayWhenReady() ? "load" : "pause";
        ms.setMetadata(new MediaMetadata.Builder().putString(MediaMetadata.METADATA_KEY_TITLE, src.optString("name"))
                .putString(MediaMetadata.METADATA_KEY_ARTIST, title.length() > 0 ? title : "Radio en directo").build());
        ms.setPlaybackState(new PlaybackState.Builder().setActions(PlaybackState.ACTION_PLAY | PlaybackState.ACTION_PAUSE | PlaybackState.ACTION_PLAY_PAUSE | PlaybackState.ACTION_STOP)
                .setState(state.equals("play") ? PlaybackState.STATE_PLAYING : state.equals("load") ? PlaybackState.STATE_BUFFERING : PlaybackState.STATE_PAUSED, 0, 1f).build());
        note();
        fire();
    }

    private static void fire() { if (changed != null) changed.run(); }

    private void session() {
        if (ms != null) return;
        ms = new MediaSession(this, "MisTurnosRadio");
        ms.setCallback(new MediaSession.Callback() {
            @Override public void onPlay() { if (p != null && !p.getPlayWhenReady()) cmd(PlaySvc.this, TOGGLE, 0); }
            @Override public void onPause() { if (p != null) p.pause(); }
            @Override public void onStop() { end(); }
        });
        ms.setActive(true);
    }

    private PendingIntent act(String a, int rc) {
        return PendingIntent.getService(this, rc, new Intent(this, PlaySvc.class).setAction(a), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private Notification notif() {
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        Notification.Builder b;
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(new NotificationChannel(CH, "Radio", NotificationManager.IMPORTANCE_LOW));
            b = new Notification.Builder(this, CH);
        } else b = new Notification.Builder(this);
        boolean on = state.equals("play") || state.equals("load");
        Intent open = getPackageManager().getLaunchIntentForPackage(getPackageName());
        b.setSmallIcon(android.R.drawable.ic_media_play).setContentTitle(src.optString("name", "Radio"))
                .setContentText(state.equals("err") ? "Esta emisora no responde ahora" : title.length() > 0 ? title : "Radio en directo")
                .setVisibility(Notification.VISIBILITY_PUBLIC).setOngoing(on).setShowWhen(false)
                .setContentIntent(PendingIntent.getActivity(this, 80, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE))
                .setDeleteIntent(act(STOP, 83))
                .addAction(new Notification.Action.Builder(Icon.createWithResource(this, on ? android.R.drawable.ic_media_pause : android.R.drawable.ic_media_play), on ? "Pausa" : "Seguir", act(TOGGLE, 81)).build())
                .addAction(new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel), "Parar", act(STOP, 82)).build())
                .setStyle(new Notification.MediaStyle().setMediaSession(ms.getSessionToken()).setShowActionsInCompactView(0, 1));
        return b.build();
    }
    private void front() {
        if (Build.VERSION.SDK_INT >= 29) startForeground(7002, notif(), ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK);
        else startForeground(7002, notif());
    }
    private void note() { ((NotificationManager) getSystemService(NOTIFICATION_SERVICE)).notify(7002, notif()); }

    private void end() {
        h.removeCallbacksAndMessages(null);
        if (p != null) { p.release(); p = null; }
        if (ms != null) { ms.release(); ms = null; }
        src = null; title = ""; state = "off"; offAt = 0;
        fire();
        stopForeground(true);
        stopSelf();
    }
    @Override public void onDestroy() { if (src != null) end(); super.onDestroy(); }
}
