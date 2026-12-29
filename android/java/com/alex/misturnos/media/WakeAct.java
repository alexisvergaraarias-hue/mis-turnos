package com.alex.misturnos.media;

import android.app.Activity;
import android.app.KeyguardManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.os.Bundle;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextClock;
import android.widget.TextView;
import android.view.TextureView;
import org.json.JSONObject;

/** Pantalla del despertador, también con el móvil bloqueado. */
public class WakeAct extends Activity {
    private TextView note;
    private TextureView video;
    private FrameLayout box;

    private int dp(float v) { return Math.round(v * getResources().getDisplayMetrics().density); }

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (Build.VERSION.SDK_INT >= 27) { setShowWhenLocked(true); setTurnScreenOn(true); }
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON | WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED | WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON);
        if (WakeSvc.now == null) { finish(); return; }
        build(WakeSvc.now);
        WakeSvc.changed = () -> runOnUiThread(this::refresh);
        refresh();
    }

    private TextView text(String s, float sp, int col, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(sp);
        t.setTextColor(col);
        t.setGravity(Gravity.CENTER);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        return t;
    }

    private Button btn(String s, int bg, int fg, float sp, int hdp, View.OnClickListener l) {
        Button b = new Button(this);
        b.setText(s);
        b.setAllCaps(false);
        b.setTextSize(sp);
        b.setTextColor(fg);
        b.setTypeface(Typeface.DEFAULT_BOLD);
        b.setStateListAnimator(null);
        GradientDrawable d = new GradientDrawable();
        d.setColor(bg);
        d.setCornerRadius(dp(hdp / 2f));
        b.setBackground(d);
        b.setOnClickListener(l);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1, dp(hdp));
        p.topMargin = dp(12);
        b.setLayoutParams(p);
        return b;
    }

    private void build(JSONObject o) {
        JSONObject src = o.optJSONObject("src");
        String k = src == null ? "tono" : src.optString("k", "tono");
        int c0 = 0xff1b2340, c1 = 0xff3a2a55;
        String slot = o.optString("slot");
        if (slot.equals("Mañana")) { c0 = 0xff2a3f73; c1 = 0xffd97b4a; } else if (slot.equals("Tarde")) { c0 = 0xff1f5f8b; c1 = 0xffe8935a; }
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM, new int[]{c0, c1});
        LinearLayout r = new LinearLayout(this);
        r.setOrientation(LinearLayout.VERTICAL);
        r.setGravity(Gravity.CENTER_HORIZONTAL);
        r.setBackground(bg);
        r.setPadding(dp(24), dp(56), dp(24), dp(36));
        getWindow().setStatusBarColor(c0);
        getWindow().setNavigationBarColor(c1);
        TextClock t = new TextClock(this);
        t.setFormat24Hour("H:mm");
        t.setFormat12Hour("H:mm");
        t.setTextSize(84);
        t.setTextColor(Color.WHITE);
        t.setTypeface(Typeface.create("sans-serif-light", Typeface.NORMAL));
        t.setGravity(Gravity.CENTER);
        r.addView(t, new LinearLayout.LayoutParams(-1, -2));
        r.addView(text(new java.text.SimpleDateFormat("EEEE, d 'de' MMMM", new java.util.Locale("es", "ES")).format(new java.util.Date()), 18, 0xe0ffffff, false));
        TextView ti = text(o.optString("title", "Despertador"), 27, Color.WHITE, true);
        ti.setPadding(0, dp(26), 0, 0);
        r.addView(ti);
        TextView su = text(o.optString("sub"), 18, 0xf0ffffff, false);
        su.setPadding(0, dp(4), 0, 0);
        r.addView(su);
        box = new FrameLayout(this);
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(-1, 0, 1);
        bp.topMargin = dp(16);
        r.addView(box, bp);
        if (k.equals("tv")) {
            video = new TextureView(this);
            box.addView(video, new FrameLayout.LayoutParams(-1, dp(200), Gravity.CENTER));
        }
        note = text("", 16, 0xe0ffffff, false);
        r.addView(note);
        int z = o.optInt("snz", 10);
        r.addView(btn("Posponer " + z + " min", Color.WHITE, 0xff1b2340, 20, 68, v -> { WakeSvc.send(this, WakeSvc.SNOOZE); finish(); }));
        r.addView(btn("Parar", 0xffe5484d, Color.WHITE, 20, 60, v -> { WakeSvc.send(this, WakeSvc.STOP); finish(); }));
        if (k.equals("radio") || k.equals("tv"))
            r.addView(btn(k.equals("tv") ? "Seguir viendo" : "Seguir escuchando", 0x33ffffff, Color.WHITE, 16, 50, v -> {
                if (k.equals("tv")) { KeyguardManager kg = (KeyguardManager) getSystemService(KEYGUARD_SERVICE); if (Build.VERSION.SDK_INT >= 26) kg.requestDismissKeyguard(this, null); }
                WakeSvc.send(this, WakeSvc.KEEP);
                finish();
            }));
        setContentView(r);
    }

    private void refresh() {
        JSONObject o = WakeSvc.now;
        if (o == null) { finish(); return; }
        JSONObject src = o.optJSONObject("src");
        note.setText(WakeSvc.notice.length() > 0 ? WakeSvc.notice : src == null ? "" : "♪ " + src.optString("name"));
        if (video != null && WakeSvc.player != null) WakeSvc.player.setVideoTextureView(video);
    }

    /** Las teclas de volumen posponen, para no tener que buscar el botón medio dormido. */
    @Override public boolean onKeyDown(int code, KeyEvent e) {
        if (code == KeyEvent.KEYCODE_VOLUME_DOWN || code == KeyEvent.KEYCODE_VOLUME_UP) { WakeSvc.send(this, WakeSvc.SNOOZE); finish(); return true; }
        return super.onKeyDown(code, e);
    }
    @Override public void onBackPressed() { }
    @Override protected void onDestroy() { if (isFinishing()) WakeSvc.changed = null; super.onDestroy(); }
}
