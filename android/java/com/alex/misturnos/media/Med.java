package com.alex.misturnos.media;

import android.app.Activity;
import android.app.AlarmManager;
import android.app.NotificationManager;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import org.json.JSONObject;

/** Lo que la página puede pedir: despertador, radio y televisión. */
public class Med {
    private final Activity a;
    private final WebView w;

    public Med(Activity a, WebView w) {
        this.a = a;
        this.w = w;
        PlaySvc.changed = () -> js("__radio", PlaySvc.info().toString());
        a.getWindow().getDecorView().post(() -> { try { Wake.arm(a.getApplicationContext()); } catch (Exception e) { /* se rearma al guardar */ } });
    }

    void js(String fn, String json) { a.runOnUiThread(() -> { try { w.evaluateJavascript("window." + fn + "&&window." + fn + "(" + json + ")", null); } catch (Exception e) { /* página cerrada */ } }); }

    @JavascriptInterface public void wakeSet(String json) { Wake.save(a.getApplicationContext(), json); }
    @JavascriptInterface public void wakeTest(String json) { a.runOnUiThread(() -> { try { Wake.ring(a.getApplicationContext(), new JSONObject(json)); } catch (Exception e) { /* nada */ } }); }
    /** Permisos que hacen falta para que suene y se vea con el móvil bloqueado, y la próxima alarma puesta. */
    @JavascriptInterface public String wakeInfo() {
        JSONObject o = new JSONObject();
        try {
            NotificationManager nm = (NotificationManager) a.getSystemService(Context.NOTIFICATION_SERVICE);
            AlarmManager am = (AlarmManager) a.getSystemService(Context.ALARM_SERVICE);
            o.put("notif", nm.areNotificationsEnabled()).put("full", Build.VERSION.SDK_INT < 34 || nm.canUseFullScreenIntent())
                    .put("exact", Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms());
            JSONObject n = Wake.next(a, System.currentTimeMillis());
            o.put("next", n == null ? 0 : n.optLong("t"));
            AlarmManager.AlarmClockInfo c = am.getNextAlarmClock();
            o.put("sys", c == null ? 0 : c.getTriggerTime());
        } catch (Exception e) { /* sin datos */ }
        return o.toString();
    }
    @JavascriptInterface public void wakeAsk(String k) {
        Uri u = Uri.parse("package:" + a.getPackageName());
        Intent i;
        if (k.equals("full") && Build.VERSION.SDK_INT >= 34) i = new Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, u);
        else if (k.equals("exact") && Build.VERSION.SDK_INT >= 31) i = new Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, u);
        else if (Build.VERSION.SDK_INT >= 26) i = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, a.getPackageName());
        else i = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, u);
        try { a.startActivity(i); } catch (Exception e) { try { a.startActivity(new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, u)); } catch (Exception x) { /* nada */ } }
    }
    @JavascriptInterface public void radio(String json) { a.runOnUiThread(() -> PlaySvc.play(a, json)); }
    @JavascriptInterface public void radioCmd(String c, int min) { a.runOnUiThread(() -> PlaySvc.cmd(a, c.equals("stop") ? PlaySvc.STOP : c.equals("timer") ? PlaySvc.TIMER : PlaySvc.TOGGLE, min)); }
    @JavascriptInterface public String radioInfo() { return PlaySvc.info().toString(); }
    @JavascriptInterface public void tv(String json) { a.startActivity(new Intent(a, TvAct.class).putExtra("c", json)); }
    @JavascriptInterface public void pick(String k) { PickAct.to = this; a.startActivity(new Intent(a, PickAct.class).putExtra("k", k)); }
    @JavascriptInterface public void open(String url) { if (url.startsWith("https://") || url.startsWith("http://")) try { a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url))); } catch (Exception e) { /* sin navegador */ } }
}
