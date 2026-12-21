set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat > app/src/main/java/$P/Blocked.kt <<'EOF'
package com.glowup.app

import android.content.Context

// Which apps get locked during focus time (chosen by the user).
object Blocked {
    val DEFAULTS = setOf(
        "com.google.android.youtube",
        "com.instagram.android",
        "com.zhiliaoapp.musically",
        "com.facebook.katana",
        "com.snapchat.android",
        "com.twitter.android"
    )

    private fun prefs(c: Context) = c.getSharedPreferences("glow", Context.MODE_PRIVATE)

    fun isSet(c: Context): Boolean = prefs(c).contains("blocked")

    fun load(c: Context): Set<String> {
        if (!isSet(c)) return DEFAULTS
        val raw = prefs(c).getString("blocked", "") ?: ""
        return raw.split(",").filter { it.isNotEmpty() }.toSet()
    }

    fun save(c: Context, set: Set<String>) {
        prefs(c).edit().putString("blocked", set.joinToString(",")).apply()
    }
}
EOF

cat > app/src/main/java/$P/AppsActivity.kt <<'EOF'
package com.glowup.app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView

class AppsActivity : Activity() {
    private fun dp(v: Int): Int = Ui.dp(this, v)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (!Blocked.isSet(this)) Blocked.save(this, Blocked.DEFAULTS)
        val chosen: MutableSet<String> = HashSet(Blocked.load(this))

        val root = LinearLayout(this)
        root.orientation = LinearLayout.VERTICAL
        root.background = Ui.background()
        root.setPadding(dp(16), dp(12), dp(16), dp(12))

        root.addView(Ui.label(this, "Choose apps to block", 26f, Color.WHITE, true))
        val hint = Ui.label(this, "Tap an app to lock it during focus time. Locked apps show a ✔.", 13f, Ui.SOFT)
        hint.setPadding(0, dp(4), 0, dp(12))
        root.addView(hint)

        val scroll = ScrollView(this)
        val list = LinearLayout(this)
        list.orientation = LinearLayout.VERTICAL
        scroll.addView(list)
        root.addView(scroll, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))

        val done = Ui.label(this, "Done", 16f, Color.BLACK, true)
        done.gravity = Gravity.CENTER
        done.setPadding(dp(16), dp(14), dp(16), dp(14))
        done.background = Ui.round(this, Color.WHITE, 20)
        done.setOnClickListener { finish() }
        val dlp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        )
        dlp.setMargins(0, dp(10), 0, 0)
        root.addView(done, dlp)

        val pm = packageManager
        val query = Intent(Intent.ACTION_MAIN)
        query.addCategory(Intent.CATEGORY_LAUNCHER)
        val apps = pm.queryIntentActivities(query, 0)
            .filter { it.activityInfo.packageName != packageName }
            .distinctBy { it.activityInfo.packageName }
            .sortedBy { it.loadLabel(pm).toString().lowercase() }

        for (ri in apps) {
            val pkg = ri.activityInfo.packageName
            val row = LinearLayout(this)
            row.orientation = LinearLayout.HORIZONTAL
            row.gravity = Gravity.CENTER_VERTICAL
            row.setPadding(dp(12), dp(10), dp(12), dp(10))

            val icon = ImageView(this)
            icon.setImageDrawable(ri.loadIcon(pm))
            row.addView(icon, LinearLayout.LayoutParams(dp(40), dp(40)))

            val name = Ui.label(this, ri.loadLabel(pm).toString(), 16f, Color.WHITE, true)
            name.setPadding(dp(14), 0, dp(8), 0)
            row.addView(name, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))

            val mark = Ui.label(this, "", 18f, Color.BLACK, true)
            row.addView(mark)

            fun style() {
                val on = chosen.contains(pkg)
                mark.text = if (on) "✔" else ""
                name.setTextColor(if (on) Color.BLACK else Color.WHITE)
                row.background = Ui.round(this, if (on) Color.WHITE else Ui.CARD, 12)
            }
            style()
            row.setOnClickListener {
                if (chosen.contains(pkg)) chosen.remove(pkg) else chosen.add(pkg)
                Blocked.save(this, chosen)
                style()
            }

            val lp = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
            lp.setMargins(0, 0, 0, dp(6))
            list.addView(row, lp)
        }
    }
}
EOF
