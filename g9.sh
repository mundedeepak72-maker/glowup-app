set -e
python3 - <<'PY'
base = 'app/src/main/java/com/glowup/app/'

def patch(path, pairs):
    s = open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert old in s, path + ' missing: ' + old[:50]
        s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)

# black and white colours, and a block list that can change
patch(base + 'Ui.kt', [
    ('"#1A0B3B"', '"#000000"'),
    ('"#3B1466"', '"#121212"'),
    ('"#FF4FA3"', '"#FFFFFF"'),
    ('"#4DEBFF"', '"#CFCFCF"'),
    ('"#2A1556"', '"#1E1E1E"'),
    ('"#B9A6E8"', '"#9B9B9B"'),
    ('    val BLOCKED = setOf(', '    var BLOCKED: Set<String> = setOf('),
])

# black text on white (active) items
patch(base + 'MainActivity.kt', [
    ('row.setTextColor(if (on) Color.WHITE else Ui.SOFT)',
     'row.setTextColor(if (on) Color.BLACK else Ui.SOFT)'),
    ('            tabs[i].background = Ui.round(this, if (i == day) Ui.PINK else Ui.CARD, 12)\n',
     '            tabs[i].background = Ui.round(this, if (i == day) Ui.PINK else Ui.CARD, 12)\n'
     '            tabs[i].setTextColor(if (i == day) Color.BLACK else Color.WHITE)\n'),
    ('            status.background = Ui.round(this, Ui.PINK, 18)\n',
     '            status.background = Ui.round(this, Ui.PINK, 18)\n'
     '            status.setTextColor(Color.BLACK)\n'),
    ('            status.background = Ui.round(this, Ui.CARD, 18, Ui.CYAN)\n',
     '            status.background = Ui.round(this, Ui.CARD, 18, Ui.CYAN)\n'
     '            status.setTextColor(Color.WHITE)\n'),
    ('            master.setTextColor(Color.WHITE)\n',
     '            master.setTextColor(Color.BLACK)\n'),
    # after turning on focus, first pick the apps to block
    ('        setAuto(true)\n',
     '''        if (!Blocked.isSet(this)) {
            Toast.makeText(this, "Pick the apps to block, then tap Turn on auto focus again", Toast.LENGTH_LONG).show()
            startActivity(Intent(this, AppsActivity::class.java))
            return
        }
        setAuto(true)
'''),
    # always-available button to change the blocked apps
    ('        root.addView(status, margin(0, 0, 0, 10))\n',
     '''        root.addView(status, margin(0, 0, 0, 10))
        root.addView(
            action("Choose apps to block") { startActivity(Intent(this, AppsActivity::class.java)) },
            margin(0, 0, 0, 10)
        )
'''),
])

# the service reads the chosen apps
patch(base + 'FocusService.kt', [
    ('            val focus = Schedule.inFocus(this@FocusService)\n',
     '            Config.BLOCKED = Blocked.load(this@FocusService)\n'
     '            val focus = Schedule.inFocus(this@FocusService)\n'),
])

patch(base + 'BlockActivity.kt', [
    ('"Back to Glow Up", 16f, Color.WHITE, true)', '"Back to Glow Up", 16f, Color.BLACK, true)'),
])

# manifest: see installed apps + register the picker screen
patch('app/src/main/AndroidManifest.xml', [
    ('    <application\n',
     '''    <queries>
        <intent>
            <action android:name="android.intent.action.MAIN" />
            <category android:name="android.intent.category.LAUNCHER" />
        </intent>
    </queries>

    <application
'''),
    ('        <service\n',
     '''        <activity
            android:name=".AppsActivity"
            android:exported="false" />

        <service
'''),
])

# black and white app icon
patch('app/src/main/res/drawable/ic_launcher.xml', [
    ('#2A1556', '#000000'),
    ('#FF4FA3', '#FFFFFF'),
])
PY
