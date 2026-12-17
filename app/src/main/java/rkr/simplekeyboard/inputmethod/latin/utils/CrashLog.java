/* Copyright 2026 AppWizz Kai
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *      http://www.apache.org/licenses/LICENSE-2.0
 */
package rkr.simplekeyboard.inputmethod.latin.utils;

import android.content.Context;

import java.io.File;
import java.io.FileWriter;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;

/** Records the last uncaught exception so it can be shown in settings. */
public final class CrashLog {
    private static boolean sInstalled;

    private CrashLog() {
    }

    public static File file(final Context context) {
        return new File(context.getFilesDir(), "last_crash.txt");
    }

    public static synchronized void install(final Context context) {
        if (sInstalled) {
            return;
        }
        sInstalled = true;
        final Context appContext = context.getApplicationContext();
        final Thread.UncaughtExceptionHandler previous =
                Thread.getDefaultUncaughtExceptionHandler();
        Thread.setDefaultUncaughtExceptionHandler((thread, error) -> {
            try {
                final StringWriter sw = new StringWriter();
                error.printStackTrace(new PrintWriter(sw));
                try (FileWriter writer = new FileWriter(file(appContext))) {
                    writer.write(sw.toString());
                }
            } catch (Exception ignored) {
                // Never mask the original crash.
            }
            if (previous != null) {
                previous.uncaughtException(thread, error);
            }
        });
    }

    public static String read(final Context context) {
        try {
            final File file = file(context);
            if (!file.exists()) {
                return null;
            }
            return new String(Files.readAllBytes(file.toPath()), StandardCharsets.UTF_8);
        } catch (Exception e) {
            return null;
        }
    }

    public static void clear(final Context context) {
        //noinspection ResultOfMethodCallIgnored
        file(context).delete();
    }
}
