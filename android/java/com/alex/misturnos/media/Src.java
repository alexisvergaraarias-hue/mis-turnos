package com.alex.misturnos.media;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.NetworkCapabilities;
import android.net.Uri;
import androidx.media3.common.AudioAttributes;
import androidx.media3.common.C;
import androidx.media3.common.MediaItem;
import androidx.media3.common.MimeTypes;
import androidx.media3.datasource.DefaultDataSource;
import androidx.media3.datasource.DefaultHttpDataSource;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONObject;

/** Lo común a la radio, la tele y el despertador: crear el reproductor y leer de dónde sale el sonido. */
final class Src {
    static final String UA = "MisTurnos/1.0 (Android)";
    static final String TONO = "asset:///www/tonos/amanecer.mp3";

    private Src() {}

    static ExoPlayer player(Context c, JSONObject src, boolean alarm) {
        Map<String, String> h = new HashMap<>();
        String ua = UA;
        JSONObject hs = src == null ? null : src.optJSONObject("h");
        if (hs != null) {
            for (java.util.Iterator<String> it = hs.keys(); it.hasNext();) {
                String k = it.next();
                if (k.equalsIgnoreCase("User-Agent")) ua = hs.optString(k); else h.put(k, hs.optString(k));
            }
        }
        DefaultHttpDataSource.Factory http = new DefaultHttpDataSource.Factory().setUserAgent(ua)
                .setAllowCrossProtocolRedirects(true).setConnectTimeoutMs(9000).setReadTimeoutMs(12000).setDefaultRequestProperties(h);
        ExoPlayer p = new ExoPlayer.Builder(c)
                .setMediaSourceFactory(new DefaultMediaSourceFactory(new DefaultDataSource.Factory(c, http))).build();
        p.setAudioAttributes(new AudioAttributes.Builder().setUsage(alarm ? C.USAGE_ALARM : C.USAGE_MEDIA)
                .setContentType(C.AUDIO_CONTENT_TYPE_MUSIC).build(), !alarm);
        p.setWakeMode(C.WAKE_MODE_NETWORK);
        return p;
    }

    static MediaItem item(String url) {
        MediaItem.Builder b = new MediaItem.Builder().setUri(Uri.parse(url));
        int q = url.indexOf('?');
        String path = (q < 0 ? url : url.substring(0, q)).toLowerCase();
        if (path.endsWith(".m3u8")) b.setMimeType(MimeTypes.APPLICATION_M3U8);
        return b.build();
    }

    static List<String> urls(JSONObject src) {
        List<String> out = new ArrayList<>();
        JSONArray a = src == null ? null : src.optJSONArray("urls");
        if (a != null) for (int i = 0; i < a.length(); i++) { String u = a.optString(i); if (u.length() > 0) out.add(u); }
        return out;
    }

    static boolean online(Context c) {
        try {
            ConnectivityManager m = (ConnectivityManager) c.getSystemService(Context.CONNECTIVITY_SERVICE);
            NetworkCapabilities n = m.getNetworkCapabilities(m.getActiveNetwork());
            return n != null && n.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET);
        } catch (Exception e) { return true; }
    }
}
