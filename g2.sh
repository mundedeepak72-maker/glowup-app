set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat > app/src/main/java/$P/Ui.kt <<'EOF'
package com.glowup.app

import android.app.AppOpsManager
import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.provider.Settings
import android.widget.TextView

object Config {
    // Apps locked during focus time. Add more package names here.
    val BLOCKED = setOf(
        "com.google.android.youtube",
        "com.instagram.android",
        "com.zhiliaoapp.musically",
        "com.facebook.katana",
        "com.snapchat.android",
        "com.twitter.android"
    )
}

object Perm {
    fun usage(c: Context): Boolean {
        val ops = c.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = ops.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            c.packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    fun overlay(c: Context): Boolean = Settings.canDrawOverlays(c)
}

object Ui {
    val BG1 = Color.parseColor("#1A0B3B")
    val BG2 = Color.parseColor("#3B1466")
    val PINK = Color.parseColor("#FF4FA3")
    val CYAN = Color.parseColor("#4DEBFF")
    val CARD = Color.parseColor("#2A1556")
    val SOFT = Color.parseColor("#B9A6E8")

    val QUOTES = listOf(
        "Lock in. Level up. ✦",
        "Doomscroll later. Glow up now.",
        "Main character energy only. ★",
        "Future you is watching. Make them proud.",
        "One focused hour beats ten distracted ones.",
        "Your arc starts when the phone goes down. ⚡"
    )

    fun dp(c: Context, v: Int): Int = (v * c.resources.displayMetrics.density).toInt()

    fun background(): GradientDrawable {
        return GradientDrawable(GradientDrawable.Orientation.TOP_BOTTOM, intArrayOf(BG1, BG2))
    }

    fun round(c: Context, fill: Int, radius: Int, stroke: Int = Color.TRANSPARENT): GradientDrawable {
        val g = GradientDrawable()
        g.setColor(fill)
        g.cornerRadius = dp(c, radius).toFloat()
        if (stroke != Color.TRANSPARENT) g.setStroke(dp(c, 2), stroke)
        return g
    }

    fun label(c: Context, text: String, size: Float, color: Int, bold: Boolean = false): TextView {
        val t = TextView(c)
        t.text = text
        t.textSize = size
        t.setTextColor(color)
        if (bold) t.setTypeface(t.typeface, Typeface.BOLD)
        return t
    }
}
EOF

cat > app/src/main/java/$P/Schedule.kt <<'EOF'
package com.glowup.app

import android.content.Context
import java.util.Calendar

// The timetable: 7 days x 48 half-hour slots. A slot key is day * 48 + slot.
// Day 0 = Sunday. Slot 0 = 00:00-00:30.
object Schedule {
    const val SLOTS = 48
    val DAYS = arrayOf("Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat")

    private fun prefs(c: Context) = c.getSharedPreferences("glow", Context.MODE_PRIVATE)

    fun key(day: Int, slot: Int): Int = day * SLOTS + slot

    fun load(c: Context): MutableSet<Int> {
        val raw = prefs(c).getString("slots", "") ?: ""
        val set = HashSet<Int>()
        for (p in raw.split(",")) {
            val n = p.trim().toIntOrNull()
            if (n != null) set.add(n)
        }
        return set
    }

    fun save(c: Context, set: Set<Int>) {
        prefs(c).edit().putString("slots", set.joinToString(",")).apply()
    }

    private fun nowKey(): Int {
        val cal = Calendar.getInstance()
        val d = cal.get(Calendar.DAY_OF_WEEK) - 1
        val s = cal.get(Calendar.HOUR_OF_DAY) * 2 + cal.get(Calendar.MINUTE) / 30
        return key(d, s)
    }

    fun inFocus(c: Context): Boolean = load(c).contains(nowKey())

    private fun time(slot: Int): String {
        val h = slot / 2
        val m = if (slot % 2 == 0) 0 else 30
        return String.format("%02d:%02d", h, m)
    }

    fun slotLabel(slot: Int): String = time(slot) + " - " + time(slot + 1)

    fun nextFocus(c: Context): String? {
        val set = load(c)
        val start = nowKey()
        val total = 7 * SLOTS
        for (i in 1..total) {
            val k = (start + i) % total
            if (set.contains(k)) {
                return DAYS[k / SLOTS] + " " + time(k % SLOTS)
            }
        }
        return null
    }
}
EOF
