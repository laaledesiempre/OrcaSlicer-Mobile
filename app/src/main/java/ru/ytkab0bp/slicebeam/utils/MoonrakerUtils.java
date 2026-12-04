package ru.ytkab0bp.slicebeam.utils;

import org.json.JSONException;
import org.json.JSONObject;

public final class MoonrakerUtils {
    private MoonrakerUtils() {}

    public static String normalizeBaseUrl(String host) {
        String url = host.trim();
        if (!url.startsWith("http://") && !url.startsWith("https://")) {
            url = "http://" + url;
        }
        while (url.endsWith("/")) {
            url = url.substring(0, url.length() - 1);
        }
        return url;
    }

    public static String uploadUrl(String host) {
        return normalizeBaseUrl(host) + "/server/files/upload";
    }

    public static String printStartUrl(String host) {
        return normalizeBaseUrl(host) + "/printer/print/start";
    }

    public static String printStartBody(String filename) throws JSONException {
        return new JSONObject().put("filename", filename).toString();
    }

    public static void validateUploadResponse(byte[] responseBody) throws JSONException {
        JSONObject response = new JSONObject(new String(responseBody));
        JSONObject result = response.optJSONObject("result");
        if (response.optJSONObject("item") == null && (result == null || result.optJSONObject("item") == null)) {
            throw new JSONException(response.toString());
        }
    }
}
