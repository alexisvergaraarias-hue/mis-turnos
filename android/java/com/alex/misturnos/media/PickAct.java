package com.alex.misturnos.media;

import android.app.Activity;
import android.content.ClipData;
import android.content.Intent;
import android.database.Cursor;
import android.media.Ringtone;
import android.media.RingtoneManager;
import android.net.Uri;
import android.os.Bundle;
import android.provider.OpenableColumns;
import org.json.JSONArray;
import org.json.JSONObject;

/** Abre el selector del móvil: canciones guardadas o sus tonos de alarma. */
public class PickAct extends Activity {
    static Med to;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        if (b != null) return;
        boolean mus = "mus".equals(getIntent().getStringExtra("k"));
        Intent i;
        if (mus) i = new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("audio/*").putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true);
        else i = new Intent(RingtoneManager.ACTION_RINGTONE_PICKER).putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false).putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, false)
                .putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "Tono de alarma");
        try { startActivityForResult(i, mus ? 1 : 2); } catch (Exception e) { back(new JSONArray()); }
    }

    @Override protected void onActivityResult(int rq, int rs, Intent d) {
        JSONArray a = new JSONArray();
        if (rs == RESULT_OK && d != null) {
            if (rq == 1) {
                ClipData c = d.getClipData();
                if (c != null) for (int i = 0; i < c.getItemCount() && i < 60; i++) add(a, c.getItemAt(i).getUri());
                else if (d.getData() != null) add(a, d.getData());
            } else {
                Uri u = d.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI);
                if (u != null) {
                    String n = "Tono del móvil";
                    try { Ringtone r = RingtoneManager.getRingtone(this, u); if (r != null) n = r.getTitle(this); } catch (Exception e) { /* sin nombre */ }
                    try { a.put(new JSONObject().put("n", n).put("u", u.toString())); } catch (Exception e) { /* nada */ }
                }
            }
        }
        back(a);
    }

    private void add(JSONArray a, Uri u) {
        try { getContentResolver().takePersistableUriPermission(u, Intent.FLAG_GRANT_READ_URI_PERMISSION); } catch (Exception e) { /* se intentará igual */ }
        String n = "Canción";
        try (Cursor c = getContentResolver().query(u, new String[]{OpenableColumns.DISPLAY_NAME}, null, null, null)) {
            if (c != null && c.moveToFirst() && c.getString(0) != null) n = c.getString(0).replaceAll("\\.[A-Za-z0-9]{2,4}$", "");
        } catch (Exception e) { /* sin nombre */ }
        try { a.put(new JSONObject().put("n", n).put("u", u.toString())); } catch (Exception e) { /* nada */ }
    }

    private void back(JSONArray a) { if (to != null) to.js("__pick", a.toString()); to = null; finish(); }
}
