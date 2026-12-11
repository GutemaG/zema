# Listen (microphone) feature: turned off

Listening through the microphone is **off** in release 1.0.0+2 and later, until
identifying by sound works well enough to publish. Off means the code stays, but
nothing in the app reaches it and the Android app doesn't ask for the
microphone, so Google Play needs no microphone declaration.

## What is hidden

| Where | What |
|---|---|
| Home and Search headers | The microphone (Listen) button |
| Now Playing, nothing playing | The "Listen" action |
| Settings → Detection → Permissions (and the first-run Allow access step) | The Microphone row |
| Settings → Detection → Identification | "Songs to identify offline" and "Clear Listen history" (the group shows only when fingerprint sharing is offered) |
| Floating lyrics | The microphone button |
| Android | The microphone permission, Keep listening's background service, the quick settings tile and the home screen widget |

Not changed: the Listen screens, Keep listening and their tests; detection
from other music apps (notification access); sharing fingerprints of your own
songs. Texts that still mention identifying by sound: `listenPrivacy`,
`detectionPrivacy` and the first-run privacy line.

## Turning it back on

1. `apps/mobile/lib/app/features.dart`: `listenEnabledProvider` returns `true`.
2. `apps/mobile/android/app/src/main/kotlin/com/zemaapp/zema/Features.kt`: `LISTEN = true`.
3. `apps/mobile/android/app/src/main/AndroidManifest.xml`: delete the
   `RECORD_AUDIO` line marked `tools:node="remove"`, then add back the
   permissions next to the others:

```xml
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE" />
```

   and these inside `<application>`, before the `audio_service` entries:

```xml
        <activity
            android:name=".QuickListenActivity"
            android:exported="false"
            android:launchMode="singleTask"
            android:taskAffinity="com.zemaapp.zema.quicklisten"
            android:excludeFromRecents="true"
            android:showWhenLocked="true"
            android:turnScreenOn="true"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
        </activity>
        <service
            android:name=".ListenTileService"
            android:exported="true"
            android:icon="@drawable/ic_listen_mic"
            android:label="@string/listen_tile_label"
            android:permission="android.permission.BIND_QUICK_SETTINGS_TILE">
            <intent-filter>
                <action android:name="android.service.quicksettings.action.QS_TILE" />
            </intent-filter>
        </service>
        <service
            android:name=".KeepListeningService"
            android:exported="false"
            android:foregroundServiceType="microphone" />
        <receiver
            android:name=".ListenWidgetProvider"
            android:exported="false"
            android:label="@string/listen_widget_label">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/listen_widget_info" />
        </receiver>
```

4. Raise the build number, build, and test Listen, Keep listening, the tile and
   the widget on a phone.
5. In Play Console → App content → Foreground service permissions, declare the
   **microphone** service: what Keep listening does, why it runs in the
   background, and a short video of it running. Update the Data safety form if
   anything about audio changes (today only fingerprints leave the phone).
