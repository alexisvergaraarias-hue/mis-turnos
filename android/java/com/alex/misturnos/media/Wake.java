package com.alex.misturnos.media;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import org.json.JSONArray;
import org.json.JSONObject;

/** Programa el despertador: guarda la lista de alarmas que calcula la app y deja puesta la siguiente en el sistema. */
public class Wake extends BroadcastReceiver {
    static final String FIRE = "com.alex.misturnos.DESPERTAR";
    private static final long MARGEN = 10 * 60000L;

    static SharedPreferences sp(Context c) { return c.getSharedPreferences("despertador", Context.MODE_PRIVATE); }

    static JSONArray list(Context c) {
        try { return new JSONArray(sp(c).getString("lista", "[]")); } catch (Exception e) { return new JSONArray(); }
    }

    /** La siguiente alarma posterior a [desde] (o la pospuesta, si va antes). */
    static JSONObject next(Context c, long desde) {
        JSONObject best = null;
        JSONArray a = list(c);
        for (int i = 0; i < a.length(); i++) {
            JSONObject o = a.optJSONObject(i);
            if (o != null && o.optLong("t") > desde && (best == null || o.optLong("t") < best.optLong("t"))) best = o;
        }
        try {
            String z = sp(c).getString("pospuesta", null);
            if (z != null) {
                JSONObject o = new JSONObject(z);
                if (o.optLong("t") > desde && (best == null || o.optLong("t") <= best.optLong("t"))) best = o;
            }
        } catch (Exception e) { /* sin pospuesta */ }
        return best;
    }

    static void save(Context c, String json) {
        sp(c).edit().putString("lista", json).commit();
        arm(c);
    }

    static void arm(Context c) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        PendingIntent pi = pi(c);
        am.cancel(pi);
        JSONObject o = next(c, System.currentTimeMillis());
        if (o == null) return;
        long t = o.optLong("t");
        Intent open = c.getPackageManager().getLaunchIntentForPackage(c.getPackageName());
        PendingIntent show = PendingIntent.getActivity(c, 71, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        try {
            if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) am.setAlarmClock(new AlarmManager.AlarmClockInfo(t, show), pi);
            else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, t, pi);
        } catch (SecurityException e) { am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, t, pi); }
    }

    private static PendingIntent pi(Context c) {
        return PendingIntent.getBroadcast(c, 70, new Intent(c, Wake.class).setAction(FIRE), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    static void snooze(Context c, JSONObject al, int min) {
        try {
            JSONObject o = new JSONObject(al.toString());
            o.put("t", System.currentTimeMillis() + min * 60000L).put("rep", 1);
            sp(c).edit().putString("pospuesta", o.toString()).commit();
        } catch (Exception e) { /* nada */ }
        arm(c);
    }

    static void ring(Context c, JSONObject o) {
        Intent i = new Intent(c, WakeSvc.class).setAction(WakeSvc.FIRE).putExtra("a", o.toString());
        if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i);
    }

    @Override public void onReceive(Context c, Intent i) {
        long now = System.currentTimeMillis(), last = sp(c).getLong("ultima", 0);
        // Con el móvil apagado o reiniciándose a la hora de la alarma, suena si no han pasado diez minutos.
        JSONObject o = next(c, Math.max(last, now - MARGEN));
        if (o != null && o.optLong("t") <= now + 1500) {
            SharedPreferences.Editor e = sp(c).edit().putLong("ultima", Math.max(o.optLong("t"), last));
            if (o.optInt("rep") == 1) e.remove("pospuesta");
            e.commit();
            ring(c, o);
        }
        arm(c);
    }
}
