package org.fum.fuma;

import android.Manifest;
import android.app.Activity;
import android.app.Instrumentation;
import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Bundle;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;

public final class Probe extends Instrumentation {
    private boolean expectPermission;
    private static native byte[] executeTranslated(byte[] input);


    @Override public void onCreate(Bundle args) {
        expectPermission = "granted".equals(args.getString("permission"));
        start();
    }

    @Override public void onStart() {
        Bundle report = new Bundle();
        try {
            Context context = getTargetContext();
            boolean granted = context.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED;
            if (granted != expectPermission) throw new AssertionError("Unexpected permission state");
            if (granted) {
                System.loadLibrary("fuma_jni");
                Path dir = context.getFilesDir().toPath();
                byte[] input;
                try (var source = context.getAssets().open("input.jsonl")) {
                    input = source.readAllBytes();
                }
                byte[] copy = input.clone();
                byte[] runtime = NativeBridge.execute(input);
                byte[] translated = executeTranslated(input);
                if (!Arrays.equals(copy, input)) throw new AssertionError("Input changed");
                try {
                    NativeBridge.execute(null);
                    throw new AssertionError("Null input accepted");
                } catch (IllegalArgumentException expected) {
                    report.putString("null-input", "rejected");
                }
                try {
                    NativeBridge.execute(new byte[65537]);
                    throw new AssertionError("Oversized input accepted");
                } catch (IllegalArgumentException expected) {
                    report.putString("oversized-input", "rejected");
                }
                Files.write(dir.resolve("runtime.jsonl"), runtime);
                Files.write(dir.resolve("translated.jsonl"), translated);
            }
            report.putString("permission", granted ? "granted" : "denied");
            finish(Activity.RESULT_OK, report);
        } catch (Throwable failure) {
            report.putString("failure", failure.toString());
            finish(Activity.RESULT_CANCELED, report);
        }
    }
}
