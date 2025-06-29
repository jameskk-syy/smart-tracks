package com.example.nusuf;

import android.content.*;
import android.database.Cursor;
import android.database.sqlite.*;
import android.graphics.Bitmap;
import android.hardware.usb.UsbManager;
import android.util.Log;

import androidx.annotation.NonNull;

import com.aratek.trustfinger.sdk.*;

import java.io.ByteArrayOutputStream;
import java.util.*;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.*;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.example.nusuf/fingerprint";
    private static final String ENROLL_STREAM = "com.example.nusuf/enrollStream";
    private static final String VERIFY_STREAM = "com.example.nusuf/verifyStream";
    private static final String TAG = "MainActivity";

    private TrustFinger mTrustFinger;
    private TrustFingerDevice mTrustFingerDevice;
    private DBHelper dbHelper;

    private EventChannel.EventSink enrollEventSink;
    private EventChannel.EventSink verifyEventSink;

    private final BroadcastReceiver usbReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            String action = intent.getAction();
            if (UsbManager.ACTION_USB_DEVICE_ATTACHED.equals(action)) {
                Log.d(TAG, "USB device attached");
                reinitializeDevice();
            } else if (UsbManager.ACTION_USB_DEVICE_DETACHED.equals(action)) {
                Log.d(TAG, "USB device detached");
                if (mTrustFingerDevice != null) {
                    mTrustFingerDevice.close();
                    mTrustFingerDevice = null;
                }
            }
        }
    };

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        dbHelper = new DBHelper(this);

        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    switch (call.method) {
                        case "initializeDevice":
                            initializeDevice(result);
                            break;
                        case "reconnectDevice":
                            reinitializeDevice();
                            result.success(true);
                            break;
                        case "enrollFingerprint":
                            String userId = call.argument("userId");
                            String name = call.argument("name");
                            enroll(userId, name, result);
                            break;
                        case "verifyFingerprint":
                            Map<String, Object> args = call.arguments();
                            List<Map<String, Object>> userList = (List<Map<String, Object>>) args.get("users");
                            verifyWithUserList(userList, result);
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

        IntentFilter filter = new IntentFilter();
        filter.addAction(UsbManager.ACTION_USB_DEVICE_ATTACHED);
        filter.addAction(UsbManager.ACTION_USB_DEVICE_DETACHED);
        registerReceiver(usbReceiver, filter);
    }

    private void enroll(String userId, String name, MethodChannel.Result result) {
        if (mTrustFingerDevice == null) {
            result.error("DEVICE_NOT_READY", "Device not initialized", null);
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

                    int width = 256, height = 360;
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

                VerifyResult r1 = mTrustFingerDevice.verify(SecurityLevel.Level4, features.get(0), features.get(1));
                VerifyResult r2 = mTrustFingerDevice.verify(SecurityLevel.Level4, features.get(0), features.get(2));
                VerifyResult r3 = mTrustFingerDevice.verify(SecurityLevel.Level4, features.get(1), features.get(2));

                if (!(r1.isMatched && r2.isMatched && r3.isMatched)) {
                    runOnUiThread(() -> result.error("MISMATCH", "Use same finger 3 times.", null));
                    return;
                }

                byte[] template = mTrustFingerDevice.generalizeTemplate(features.get(0), features.get(1), features.get(2));

                List<Map<String, Object>> existingUsers = dbHelper.getAllUsers();
                for (Map<String, Object> user : existingUsers) {
                    byte[] storedTemplate = (byte[]) user.get("template");
                    VerifyResult r = mTrustFingerDevice.verify(SecurityLevel.Level4, template, storedTemplate);
                    if (r.error == 0 && r.isMatched) {
                        runOnUiThread(() -> result.success("DUPLICATE_Fingerprint already enrolled for: " + user.get("userName")));
                        return;
                    }
                }

                long id = 1;
                runOnUiThread(() -> {
                    if (id > 0) {
                        String base64Template = android.util.Base64.encodeToString(template, android.util.Base64.NO_WRAP);
                        result.success(base64Template);
                    } else {
                        result.error("DB_ERROR", "Failed to insert", null);
                    }
                });
            } catch (Exception e) {
                runOnUiThread(() -> result.error("ENROLL_ERROR", e.getMessage(), null));
            }
        }).start();
    }

   private void verifyWithUserList(List<Map<String, Object>> userList, MethodChannel.Result result) {
    if (mTrustFingerDevice == null) {
        result.error("DEVICE_NOT_READY", "Device not initialized", null);
        return;
    }

    new Thread(() -> {
        try {
            byte[] rawData = null;
            int quality = 0;
            long start = System.currentTimeMillis();
            long TIMEOUT = 10000; // 10 seconds

            while ((System.currentTimeMillis() - start) < TIMEOUT) {
                rawData = mTrustFingerDevice.captureRawData();
                quality = mTrustFingerDevice.rawDataQuality(rawData);

                // Liveness detection
                LfdStatus livenessStatus = mTrustFingerDevice.getFingerLiveness(rawData, 2);
                boolean isLive = (livenessStatus.livenessStatus == LfdStatus.NORMAL);

                // Convert to image
                int width = 256, height = 360;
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

                // Send real-time update to Flutter
                if (verifyEventSink != null) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("image", imageBytes);
                    map.put("quality", quality);
                    map.put("liveness", isLive);

                    runOnUiThread(() -> verifyEventSink.success(map));
                }

                if (quality >= 50) break;

                Thread.sleep(200);
            }

            if (quality < 50) {
                runOnUiThread(() -> result.error("LOW_QUALITY", "Fingerprint quality too low", null));
                return;
            }

            byte[] capturedFeature = mTrustFingerDevice.extractFeature(rawData, FingerPosition.Unknown);
            Map<String, Object> bestMatch = null;
            int maxSimilarity = 0;

            for (Map<String, Object> user : userList) {
                String base64 = (String) user.get("fingerDataBase64");
                if (base64 == null || base64.isEmpty()) continue;

                byte[] template = Base64.getDecoder().decode(base64);
                VerifyResult r = mTrustFingerDevice.verify(SecurityLevel.Level4, capturedFeature, template);

                if (r.error == 0 && r.isMatched && r.similarity > maxSimilarity) {
                    bestMatch = user;
                    maxSimilarity = r.similarity;
                }
            }

            Map<String, Object> matchResult = new HashMap<>();
            if (bestMatch != null) {
                matchResult.put("matched", true);
                matchResult.put("userId", bestMatch.get("userId"));
                matchResult.put("userName", bestMatch.get("firstName"));
                matchResult.put("lastName", bestMatch.get("lastName")); // Adjust key if needed
                matchResult.put("similarity", maxSimilarity);
            } else {
                matchResult.put("matched", false);
            }

            runOnUiThread(() -> result.success(matchResult));
        } catch (Exception e) {
            runOnUiThread(() -> result.error("VERIFY_ERROR", e.getMessage(), null));
        }
    }).start();
} private void initializeDevice(MethodChannel.Result result) {
        try {
            mTrustFinger = TrustFinger.getInstance(getApplicationContext());
            mTrustFinger.initialize();
            mTrustFinger.openDevice(0, new DeviceOpenListener() {
                @Override
                public void openSuccess(TrustFingerDevice device) {
                    mTrustFingerDevice = device;
                    Log.d(TAG, "Device opened");
                    result.success(true);
                }

                @Override
                public void openFail(String msg) {
                    Log.e(TAG, "Device open failed: " + msg);
                    result.error("DEVICE_ERROR", msg, null);
                }
            });
        } catch (Exception e) {
            result.error("INIT_ERROR", e.getMessage(), null);
        }
    }

    private void reinitializeDevice() {
        try {
            if (mTrustFingerDevice != null) mTrustFingerDevice.close();
            if (mTrustFinger == null) {
                mTrustFinger = TrustFinger.getInstance(getApplicationContext());
                mTrustFinger.initialize();
            }
            mTrustFinger.openDevice(0, new DeviceOpenListener() {
                @Override
                public void openSuccess(TrustFingerDevice device) {
                    mTrustFingerDevice = device;
                    Log.d(TAG, "Device reattached and opened.");
                }

                @Override
                public void openFail(String msg) {
                    Log.e(TAG, "Device reattach failed: " + msg);
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "Reinit error: " + e.getMessage());
        }
    }

    @Override
    protected void onDestroy() {
        super.onDestroy();
        try {
            unregisterReceiver(usbReceiver);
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
