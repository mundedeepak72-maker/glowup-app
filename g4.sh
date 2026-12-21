set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat >> app/src/main/java/$P/MainActivity.kt <<'EOF'
    private fun styleRow(row: TextView, s: Int) {
        val on = slots.contains(Schedule.key(day, s))
        row.text = Schedule.slotLabel(s) + (if (on) "      ★ FOCUS" else "")
        row.setTextColor(if (on) Color.WHITE else Ui.SOFT)
        row.background = Ui.round(this, if (on) Ui.PINK else Ui.CARD, 12)
    }

    private fun buildList() {
        list.removeAllViews()
        for (s in 0 until Schedule.SLOTS) {
            val row = Ui.label(this, "", 15f, Color.WHITE, true)
            row.setPadding(dp(16), dp(12), dp(16), dp(12))
            row.setOnClickListener { toggle(s) }
            styleRow(row, s)
            list.addView(row, margin(0, 0, 0, 6))
        }
        updateTabs()
        refreshStatus()
    }

    private fun toggle(s: Int) {
        val k = Schedule.key(day, s)
        if (slots.contains(k)) slots.remove(k) else slots.add(k)
        Schedule.save(this, slots)
        styleRow(list.getChildAt(s) as TextView, s)
        updateTabs()
        refreshStatus()
    }

    private fun fillDay(on: Boolean) {
        for (s in 0 until Schedule.SLOTS) {
            if (on) slots.add(Schedule.key(day, s)) else slots.remove(Schedule.key(day, s))
        }
        Schedule.save(this, slots)
        buildList()
    }

    private fun copyDay() {
        for (d in 0 until 7) {
            for (s in 0 until Schedule.SLOTS) {
                if (slots.contains(Schedule.key(day, s))) {
                    slots.add(Schedule.key(d, s))
                } else {
                    slots.remove(Schedule.key(d, s))
                }
            }
        }
        Schedule.save(this, slots)
        Toast.makeText(this, "Copied to every day", Toast.LENGTH_SHORT).show()
        buildList()
    }

    private fun updateTabs() {
        for (i in 0 until 7) {
            var has = false
            for (s in 0 until Schedule.SLOTS) {
                if (slots.contains(Schedule.key(i, s))) has = true
            }
            tabs[i].text = Schedule.DAYS[i] + (if (has) "\n●" else "\n ")
            tabs[i].background = Ui.round(this, if (i == day) Ui.PINK else Ui.CARD, 12)
        }
    }

    private fun refreshStatus() {
        if (Schedule.inFocus(this)) {
            status.text = "LOCK IN  ⚡\nFocus time is ON. Distracting apps are locked."
            status.background = Ui.round(this, Ui.PINK, 18)
        } else {
            val next = Schedule.nextFocus(this)
            val line = if (next != null) "Next focus: " + next else "No focus times yet. Tap the slots below."
            status.text = "Free time  ☆\n" + line
            status.background = Ui.round(this, Ui.CARD, 18, Ui.CYAN)
        }
    }

    private fun autoOn(): Boolean =
        getSharedPreferences("glow", Context.MODE_PRIVATE).getBoolean("auto", false)

    private fun setAuto(v: Boolean) {
        getSharedPreferences("glow", Context.MODE_PRIVATE).edit().putBoolean("auto", v).apply()
    }

    private fun updateMaster() {
        if (autoOn()) {
            master.text = "AUTO FOCUS ON  ✦\ntap to turn off"
            master.setTextColor(Ui.BG1)
            master.background = Ui.round(this, Ui.CYAN, 20)
        } else {
            master.text = "TURN ON AUTO FOCUS"
            master.setTextColor(Color.WHITE)
            master.background = Ui.round(this, Ui.PINK, 20)
        }
    }

    private fun onMaster() {
        if (autoOn()) {
            setAuto(false)
            stopService(Intent(this, FocusService::class.java))
            updateMaster()
            return
        }
        if (!Perm.usage(this)) {
            Toast.makeText(this, "Find Glow Up in the list and turn on Usage access", Toast.LENGTH_LONG).show()
            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
            return
        }
        if (!Perm.overlay(this)) {
            Toast.makeText(this, "Allow Glow Up to display over other apps", Toast.LENGTH_LONG).show()
            startActivity(
                Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:" + packageName))
            )
            return
        }
        setAuto(true)
        Auto.start(this)
        updateMaster()
        Toast.makeText(this, "Auto focus is on. Stay locked in!", Toast.LENGTH_LONG).show()
    }
}
EOF
