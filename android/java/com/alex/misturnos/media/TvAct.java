package com.alex.misturnos.media;

import android.app.Activity;
import android.app.PictureInPictureParams;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.res.Configuration;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.util.Rational;
import android.view.Gravity;
import android.view.SurfaceView;
import android.view.View;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;
import androidx.media3.common.PlaybackException;
import androidx.media3.common.Player;
import androidx.media3.common.VideoSize;
import androidx.media3.exoplayer.ExoPlayer;
import java.util.List;
import org.json.JSONObject;

/** Televisión en directo a pantalla completa, con ventana flotante. */
public class TvAct extends Activity {
    private final Handler h = new Handler(Looper.getMainLooper());
    private ExoPlayer p;
    private SurfaceView sv;
    private FrameLayout root;
    private LinearLayout bar;
    private TextView msg, pause, web;
    private ProgressBar wait;
    private List<String> urls;
    private JSONObject ch;
    private int at = -1;
    private float ratio = 16f / 9f;

    private int dp(float v) { return Math.round(v * getResources().getDisplayMetrics().density); }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);
        sv = new SurfaceView(this);
        root.addView(sv, new FrameLayout.LayoutParams(-1, -1, Gravity.CENTER));
        wait = new ProgressBar(this);
        root.addView(wait, new FrameLayout.LayoutParams(dp(52), dp(52), Gravity.CENTER));
        msg = new TextView(this);
        msg.setTextColor(Color.WHITE);
        msg.setTextSize(17);
        msg.setGravity(Gravity.CENTER);
        msg.setPadding(dp(28), 0, dp(28), 0);
        msg.setVisibility(View.GONE);
        root.addView(msg, new FrameLayout.LayoutParams(-1, -2, Gravity.CENTER));
        bar = new LinearLayout(this);
        bar.setGravity(Gravity.CENTER_VERTICAL);
        bar.setPadding(dp(8), dp(8), dp(8), dp(8));
        bar.setBackgroundColor(0x99000000);
        root.addView(bar, new FrameLayout.LayoutParams(-1, -2, Gravity.TOP));
        bar.setOnApplyWindowInsetsListener((v, in) -> { v.setPadding(dp(8) + in.getSystemWindowInsetLeft(), dp(8) + in.getSystemWindowInsetTop(), dp(8) + in.getSystemWindowInsetRight(), dp(8)); return in; });
        root.setOnClickListener(v -> show(bar.getVisibility() != View.VISIBLE));
        root.addOnLayoutChangeListener((v, l, t, r, bo, ol, ot, or, ob) -> { if (r - l != or - ol || bo - t != ob - ot) fit(); });
        setContentView(root);
        PlaySvc.halt(this);
        load(getIntent());
    }

    private TextView chip(String s, String desc, View.OnClickListener l) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setContentDescription(desc);
        t.setTextColor(Color.WHITE);
        t.setTextSize(18);
        t.setGravity(Gravity.CENTER);
        t.setMinWidth(dp(48));
        t.setMinHeight(dp(48));
        t.setPadding(dp(12), 0, dp(12), 0);
        GradientDrawable d = new GradientDrawable();
        d.setColor(0x33ffffff);
        d.setCornerRadius(dp(24));
        t.setBackground(d);
        t.setOnClickListener(l);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, dp(48));
        lp.leftMargin = dp(6);
        bar.addView(t, lp);
        return t;
    }

    private void load(Intent i) {
        try { ch = new JSONObject(i.getStringExtra("c")); } catch (Exception e) { ch = new JSONObject(); }
        bar.removeAllViews();
        chip("✕", "Cerrar", v -> finish());
        TextView n = new TextView(this);
        n.setText(ch.optString("name"));
        n.setTextColor(Color.WHITE);
        n.setTextSize(18);
        n.setSingleLine(true);
        n.setPadding(dp(12), 0, dp(8), 0);
        bar.addView(n, new LinearLayout.LayoutParams(0, -2, 1));
        pause = chip("❚❚", "Pausa", v -> { if (p == null) return; if (p.getPlayWhenReady()) p.pause(); else { p.seekToDefaultPosition(); p.prepare(); p.play(); } });
        if (Build.VERSION.SDK_INT >= 26 && getPackageManager().hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)) chip("⧉", "Ventana flotante", v -> pip());
        String w = ch.optString("web");
        web = null;
        if (w.startsWith("http")) web = chip("Web", "Abrir la web del canal", v -> { try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(w))); } catch (Exception e) { /* sin navegador */ } });
        urls = Src.urls(ch);
        at = -1;
        if (p != null) p.release();
        p = Src.player(this, ch, false);
        p.setVideoSurfaceView(sv);
        p.addListener(new Player.Listener() {
            @Override public void onPlayerError(PlaybackException e) { next(); }
            @Override public void onVideoSizeChanged(VideoSize s) { if (s.width > 0 && s.height > 0) { ratio = s.width * s.pixelWidthHeightRatio / s.height; fit(); } }
            @Override public void onIsPlayingChanged(boolean on) { pause.setText(on ? "❚❚" : "▶"); if (on) { h.removeCallbacks(dog); msg.setVisibility(View.GONE); } }
            @Override public void onPlaybackStateChanged(int s) { wait.setVisibility(s == Player.STATE_BUFFERING ? View.VISIBLE : View.GONE); }
        });
        next();
        show(true);
    }

    private final Runnable dog = this::next;
    private final Runnable hide = () -> show(false);

    private void next() {
        h.removeCallbacks(dog);
        if (++at >= urls.size()) {
            p.stop();
            wait.setVisibility(View.GONE);
            msg.setText("Este canal no responde ahora." + (web != null ? "\nPrueba con «Web», arriba." : ""));
            msg.setVisibility(View.VISIBLE);
            show(true);
            h.removeCallbacks(hide);
            return;
        }
        p.setMediaItem(Src.item(urls.get(at)));
        p.prepare();
        p.play();
        h.postDelayed(dog, 20000);
    }

    /** El vídeo entero, sin deformar, ajustado a la pantalla. */
    private void fit() {
        int w = root.getWidth(), ht = root.getHeight();
        if (w == 0 || ht == 0) return;
        FrameLayout.LayoutParams lp = (FrameLayout.LayoutParams) sv.getLayoutParams();
        if (w / (float) ht > ratio) { lp.height = ht; lp.width = Math.round(ht * ratio); } else { lp.width = w; lp.height = Math.round(w / ratio); }
        root.post(() -> sv.setLayoutParams(lp));
    }

    private void show(boolean on) {
        h.removeCallbacks(hide);
        bar.setVisibility(on ? View.VISIBLE : View.GONE);
        root.setSystemUiVisibility(on ? 0x700 : 0x700 | 0x1006);
        if (on) h.postDelayed(hide, 4500);
    }

    private void pip() {
        if (Build.VERSION.SDK_INT < 26 || p == null || !p.isPlaying()) return;
        try {
            show(false);
            float r = Math.max(.5f, Math.min(2.3f, ratio));
            enterPictureInPictureMode(new PictureInPictureParams.Builder().setAspectRatio(new Rational(Math.round(r * 100), 100)).build());
        } catch (Exception e) { /* no lo permite el móvil */ }
    }
    @Override public void onPictureInPictureModeChanged(boolean in, Configuration c) { super.onPictureInPictureModeChanged(in, c); if (in) show(false); }
    @Override protected void onUserLeaveHint() { super.onUserLeaveHint(); pip(); }
    @Override protected void onNewIntent(Intent i) { super.onNewIntent(i); setIntent(i); load(i); }
    @Override protected void onStop() { super.onStop(); if (p != null) p.pause(); if (Build.VERSION.SDK_INT >= 26 && isInPictureInPictureMode()) finish(); }
    @Override protected void onDestroy() { h.removeCallbacksAndMessages(null); if (p != null) { p.release(); p = null; } super.onDestroy(); }
}
