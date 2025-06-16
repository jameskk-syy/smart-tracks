package com.example.nusuf;

import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.database.sqlite.*;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.util.Log;

import androidx.annotation.NonNull;

import com.aratek.trustfinger.sdk.*;

import java.io.ByteArrayOutputStream;
import java.util.*;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.example.nusuf/fingerprint";
    private static final String ENROLL_STREAM = "com.example.nusuf/enrollStream";
    private static final String VERIFY_STREAM = "com.example.nusuf/verifyStream";

    private static final String TAG = "MainActivity";

    private TrustFinger mTrustFinger;
    private TrustFingerDevice mTrustFingerDevice;
    private DBHelper dbHelper;
    private MethodChannel.Result pendingResult;

    private EventChannel.EventSink enrollEventSink;
    private EventChannel.EventSink verifyEventSink;

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        dbHelper = new DBHelper(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    pendingResult = result;
                    switch (call.method) {
                        case "initializeDevice":
                            initializeDevice();
                            break;
                        case "enrollFingerprint":
                            String userId = call.argument("userId");
                            String name = call.argument("name");
                            enroll(userId, name);
                            break;
                        case "verifyFingerprint":
                            verify();
                            break;
                        default:
                            result.notImplemented();
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), ENROLL_STREAM)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        enrollEventSink = events;
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        enrollEventSink = null;
                    }
                });

        new EventChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), VERIFY_STREAM)
                .setStreamHandler(new EventChannel.StreamHandler() {
                    @Override
                    public void onListen(Object arguments, EventChannel.EventSink events) {
                        verifyEventSink = events;
                    }

                    @Override
                    public void onCancel(Object arguments) {
                        verifyEventSink = null;
                    }
                });
    }

    private void initializeDevice() {
        try {
            mTrustFinger = TrustFinger.getInstance(getApplicationContext());
            mTrustFinger.initialize();
            mTrustFinger.openDevice(0, new DeviceOpenListener() {
                @Override
                public void openSuccess(TrustFingerDevice device) {
                    mTrustFingerDevice = device;
                    Log.d(TAG, "Device opened");
                    pendingResult.success(true);
                }

                @Override
                public void openFail(String msg) {
                    Log.e(TAG, "Device open failed: " + msg);
                    pendingResult.error("DEVICE_ERROR", msg, null);
                }
            });
        } catch (Exception e) {
            pendingResult.error("INIT_ERROR", e.getMessage(), null);
        }
    }

    private void enroll(String userId, String name) {
        if (mTrustFingerDevice == null) {
            pendingResult.error("DEVICE_NOT_READY", "Device not initialized", null);
            return;
        }

        new Thread(() -> {
            try {
                List<byte[]> features = new ArrayList<>();

                for (int i = 0; i < 3; i++) {
                    byte[] rawData = mTrustFingerDevice.captureRawData();
                    int quality = mTrustFingerDevice.rawDataQuality(rawData);
                    LfdStatus livenessStatus = mTrustFingerDevice.getFingerLiveness(rawData, 2);
                    boolean isLive = (livenessStatus.livenessStatus == LfdStatus.NORMAL);

                    // Convert to Bitmap
                    int width = 256;
                    int height = 360;
                    Bitmap bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
                    int[] pixels = new int[width * height];
                    for (int j = 0; j < rawData.length; j++) {
                        int grey = rawData[j] & 0xFF;
                        pixels[j] = 0xFF000000 | (grey << 16) | (grey << 8) | grey;
                    }
                    bmp.setPixels(pixels, 0, width, 0, 0, width, height);
                    ByteArrayOutputStream stream = new ByteArrayOutputStream();
                    bmp.compress(Bitmap.CompressFormat.PNG, 100, stream);
                    byte[] imageBytes = stream.toByteArray();

                    if (enrollEventSink != null) {
                        Map<String, Object> map = new HashMap<>();
                        map.put("image", imageBytes);
                        map.put("quality", quality);
                        map.put("liveness", isLive);
                        runOnUiThread(() -> enrollEventSink.success(map));
                    }

                    if (quality < 50) {
                        i--;
                        Thread.sleep(1000);
                        continue;
                    }

                    byte[] feature = mTrustFingerDevice.extractFeature(rawData, FingerPosition.Unknown);
                    features.add(feature);
                    Thread.sleep(1000);
                }

                byte[] template = mTrustFingerDevice.generalizeTemplate(
                        features.get(0), features.get(1), features.get(2));

                List<Map<String, Object>> existingUsers = dbHelper.getAllUsers();
                boolean isDuplicate = false;

                for (Map<String, Object> user : existingUsers) {
                    byte[] storedTemplate = (byte[]) user.get("template");
                    VerifyResult result = mTrustFingerDevice.verify(SecurityLevel.Level4, template, storedTemplate);
                    if (result.error == 0 && result.isMatched) {
                        isDuplicate = true;
                        break;
                    }
                }

                if (isDuplicate) {
                    runOnUiThread(() -> pendingResult.error("DUPLICATE", "Fingerprint already enrolled", null));
                } else {
                    long id = dbHelper.saveUser(userId, name, template);
                    runOnUiThread(() -> {
                        if (id > 0) {
                            pendingResult.success("Enrolled and saved");
                        } else {
                            pendingResult.error("DB_ERROR", "Failed to insert", null);
                        }
                    });
                }
            } catch (Exception e) {
                runOnUiThread(() -> pendingResult.error("ENROLL_ERROR", e.getMessage(), null));
            }
        }).start();
    }

    private void verify() {
        if (mTrustFingerDevice == null) {
            pendingResult.error("DEVICE_NOT_READY", "Device not initialized", null);
            return;
        }

        new Thread(() -> {
            try {
                byte[] rawData = null;
                int quality = 0;
                long startTime = System.currentTimeMillis();
                final long TIMEOUT = 5000;

                while ((System.currentTimeMillis() - startTime) < TIMEOUT) {
                    rawData = mTrustFingerDevice.captureRawData();
                    quality = mTrustFingerDevice.rawDataQuality(rawData);

                    if (quality >= 50) {
                        break;
                    }

                    Thread.sleep(200);
                }

                if (quality < 50) {
                    runOnUiThread(() -> pendingResult.error("POOR_QUALITY", "Try again", null));
                    return;
                }

                // Convert to Bitmap and send to stream
                int width = 256;
                int height = 360;
                Bitmap bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
                int[] pixels = new int[width * height];
                for (int i = 0; i < rawData.length; i++) {
                    int grey = rawData[i] & 0xFF;
                    pixels[i] = 0xFF000000 | (grey << 16) | (grey << 8) | grey;
                }
                bmp.setPixels(pixels, 0, width, 0, 0, width, height);
                ByteArrayOutputStream stream = new ByteArrayOutputStream();
                bmp.compress(Bitmap.CompressFormat.PNG, 100, stream);
                byte[] imageBytes = stream.toByteArray();

                LfdStatus livenessStatus = mTrustFingerDevice.getFingerLiveness(rawData, 2);
                boolean isLive = (livenessStatus.livenessStatus == LfdStatus.NORMAL);

                if (verifyEventSink != null) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("image", imageBytes);
                    map.put("quality", quality);
                    map.put("liveness", isLive);
                    runOnUiThread(() -> verifyEventSink.success(map));
                }

                byte[] capturedFeature = mTrustFingerDevice.extractFeature(rawData, FingerPosition.Unknown);

                List<Map<String, Object>> users = dbHelper.getAllUsers();
                Map<String, Object> bestMatch = null;
                int maxSimilarity = 0;

                for (Map<String, Object> user : users) {
                    byte[] storedTemplate = (byte[]) user.get("template");
                    VerifyResult result = mTrustFingerDevice.verify(SecurityLevel.Level4, capturedFeature, storedTemplate);

                    if (result.error == 0 && result.isMatched && result.similarity > maxSimilarity) {
                        bestMatch = user;
                        maxSimilarity = result.similarity;
                    }
                }

                Map<String, Object> res = new HashMap<>();
                if (bestMatch != null) {
                    res.put("matched", true);
                    res.put("userId", bestMatch.get("userId"));
                    res.put("userName", bestMatch.get("userName"));
                    res.put("similarity", maxSimilarity);
                } else {
                    res.put("matched", false);
                }

                runOnUiThread(() -> pendingResult.success(res));
            } catch (Exception e) {
                runOnUiThread(() -> pendingResult.error("VERIFY_ERROR", e.getMessage(), null));
            }
        }).start();
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        try {
            if (mTrustFingerDevice != null) mTrustFingerDevice.close();
            if (mTrustFinger != null) mTrustFinger.release();
            if (dbHelper != null) dbHelper.close();
        } catch (Exception e) {
            Log.e(TAG, "Destroy error: " + e.getMessage());
        }
    }

    private static class DBHelper extends SQLiteOpenHelper {
        public DBHelper(Context context) {
            super(context, "fingerprint.db", null, 1);
        }

        @Override
        public void onCreate(SQLiteDatabase db) {
            db.execSQL("CREATE TABLE IF NOT EXISTS users (" +
                    "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                    "userId TEXT, " +
                    "userName TEXT, " +
                    "template BLOB, " +
                    "enrolledAt DATETIME DEFAULT CURRENT_TIMESTAMP)");
        }

        @Override
        public void onUpgrade(SQLiteDatabase db, int oldVersion, int newVersion) {
            db.execSQL("DROP TABLE IF EXISTS users");
            onCreate(db);
        }

        public long saveUser(String userId, String name, byte[] template) {
            ContentValues values = new ContentValues();
            values.put("userId", userId);
            values.put("userName", name);
            values.put("template", template);
            return getWritableDatabase().insert("users", null, values);
        }

        public List<Map<String, Object>> getAllUsers() {
            List<Map<String, Object>> users = new ArrayList<>();
            Cursor c = getReadableDatabase().query("users", null, null, null, null, null, null);
            while (c.moveToNext()) {
                Map<String, Object> user = new HashMap<>();
                user.put("userId", c.getString(c.getColumnIndexOrThrow("userId")));
                user.put("userName", c.getString(c.getColumnIndexOrThrow("userName")));
                user.put("template", c.getBlob(c.getColumnIndexOrThrow("template")));
                users.add(user);
            }
            c.close();
            return users;
        }
    }
}
