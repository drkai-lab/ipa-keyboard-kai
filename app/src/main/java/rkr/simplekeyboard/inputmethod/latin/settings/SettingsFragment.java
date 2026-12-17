/*
 * Copyright (C) 2008 The Android Open Source Project
 * Copyright (C) 2025 Raimondas Rimkus
 * Copyright (C) 2021 wittmane
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package rkr.simplekeyboard.inputmethod.latin.settings;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.res.Resources;
import android.net.Uri;
import android.os.Bundle;
import android.preference.Preference;
import android.preference.PreferenceScreen;
import android.util.Log;

import rkr.simplekeyboard.inputmethod.R;
import rkr.simplekeyboard.inputmethod.latin.utils.ApplicationUtils;
import rkr.simplekeyboard.inputmethod.latin.utils.CrashLog;

public final class SettingsFragment extends InputMethodSettingsFragment {
    private static final String TAG = "SettingsFragment";

    @Override
    public void onCreate(final Bundle icicle) {
        super.onCreate(icicle);
        setHasOptionsMenu(true);
        addPreferencesFromResource(R.xml.prefs);
        final PreferenceScreen preferenceScreen = getPreferenceScreen();
        preferenceScreen.setTitle(
                ApplicationUtils.getActivityTitleResId(getActivity(), SettingsActivity.class));
        final Resources res = getResources();

        final Preference crashPreference = findPreference("last_crash");
        try {
            crashPreference.setSummary("Version "
                    + getActivity().getPackageManager().getPackageInfo(
                            getActivity().getPackageName(), 0).versionName);
        } catch (Exception ignored) {
        }
        crashPreference.setOnPreferenceClickListener(preference -> {
            final String crash = CrashLog.read(getActivity());
            final android.widget.TextView text =
                    new android.widget.TextView(getActivity());
            text.setText(crash != null ? crash
                    : "No crash recorded. / クラッシュは記録されていません。");
            text.setTextSize(11);
            final android.widget.ScrollView scroll =
                    new android.widget.ScrollView(getActivity());
            scroll.addView(text);
            new android.app.AlertDialog.Builder(getActivity())
                    .setTitle("Last crash / 前回のクラッシュ")
                    .setView(scroll)
                    .setPositiveButton("Copy / コピー", (d, w) -> {
                        if (crash != null) {
                            final android.content.ClipboardManager clipboard =
                                    (android.content.ClipboardManager) getActivity()
                                            .getSystemService(
                                                    android.content.Context.CLIPBOARD_SERVICE);
                            if (clipboard != null) {
                                clipboard.setPrimaryClip(android.content.ClipData
                                        .newPlainText("crash", crash));
                            }
                        }
                    })
                    .setNegativeButton("Clear / 消去",
                            (d, w) -> CrashLog.clear(getActivity()))
                    .setNeutralButton(android.R.string.ok, null)
                    .show();
            return true;
        });
        findPreference("privacy_policy").setOnPreferenceClickListener(new Preference.OnPreferenceClickListener() {
            @Override
            public boolean onPreferenceClick(Preference preference) {
                openUrl(res.getString(R.string.privacy_policy_url));
                return true;
            }
        });
        findPreference("license").setOnPreferenceClickListener(new Preference.OnPreferenceClickListener() {
            @Override
            public boolean onPreferenceClick(Preference preference) {
                openUrl(res.getString(R.string.license_url));
                return true;
            }
        });
    }

    private void openUrl(String uri) {
        try {
            final Intent browserIntent = new Intent(Intent.ACTION_VIEW, Uri.parse(uri));
            startActivity(browserIntent);
        } catch (ActivityNotFoundException e) {
            Log.e(TAG, "Browser not found");
        }
    }
}
