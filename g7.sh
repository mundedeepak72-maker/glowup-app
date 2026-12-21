set -e
python3 - <<'PY'
p = 'app/src/main/java/com/glowup/app/MainActivity.kt'
s = open(p, encoding='utf-8').read()

def rep(old, new):
    global s
    assert old in s, 'not found: ' + old[:40]
    s = s.replace(old, new, 1)

# hide the big button once auto focus is on, show it again when off
rep('            master.text = "AUTO FOCUS ON  ✦\\ntap to turn off"\n',
    '            master.visibility = android.view.View.GONE\n')
rep('            master.text = "TURN ON AUTO FOCUS"\n',
    '            master.visibility = android.view.View.VISIBLE\n            master.text = "TURN ON AUTO FOCUS"\n')

# long-press the title to turn auto focus off
rep('        root.addView(Ui.label(this, "GLOW UP  ✦", 32f, Ui.PINK, true))\n',
    '''        val title = Ui.label(this, "GLOW UP  ✦", 32f, Ui.PINK, true)
        title.setOnLongClickListener {
            if (autoOn()) {
                setAuto(false)
                stopService(Intent(this, FocusService::class.java))
                updateMaster()
                Toast.makeText(this, "Auto focus turned off", Toast.LENGTH_SHORT).show()
            }
            true
        }
        root.addView(title)
''')

rep('"Auto focus is on. Stay locked in!"',
    '"Auto focus is on. Long-press GLOW UP to turn it off."')

open(p, 'w', encoding='utf-8').write(s)
PY
