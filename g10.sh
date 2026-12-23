set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat > app/src/main/java/$P/AppsActivity.kt <<'EOF'
package com.glowup.app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.drawable.Drawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView

class AppsActivity : Activity() {
    private lateinit var list: LinearLayout
    private val chosen: MutableSet<String> = HashSet()

    private fun dp(v: Int): Int = Ui.dp(this, v)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (!Blocked.isSet(this)) Blocked.save(this, Blocked.DEFAULTS)
        chosen.addAll(Blocked.load(this))

        val root = LinearLayout(this)
        root.orientation = LinearLayout.VERTICAL
        root.background = Ui.background()
        root.setPadding(dp(16), dp(12), dp(16), dp(12))
        root.addView(Ui.label(this, "Choose apps to block", 26f, Color.WHITE, true))
        val hint = Ui.label(this, "Tap an app to lock it during focus time. Locked apps show a ✔.", 13f, Ui.SOFT)
        hint.setPadding(0, dp(4), 0, dp(12))
        root.addView(hint)

        val scroll = ScrollView(this)
        list = LinearLayout(this)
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
        setContentView(root)

        loadApps()
        if (Build.VERSION.SDK_INT >= 23) {
            try {
                requestPermissions(arrayOf("com.android.permission.GET_INSTALLED_APPS"), 7)
            } catch (ex: Exception) {
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        loadApps()
    }

    private fun loadApps() {
        list.removeAllViews()
        var count = 0
        try {
            val pm = packageManager
            val query = Intent(Intent.ACTION_MAIN)
            query.addCategory(Intent.CATEGORY_LAUNCHER)
            val apps = pm.queryIntentActivities(query, 0)
                .filter { it.activityInfo.packageName != packageName }
                .distinctBy { it.activityInfo.packageName }
                .sortedBy { it.loadLabel(pm).toString().lowercase() }
            for (ri in apps) {
                addRow(ri.activityInfo.packageName, ri.loadLabel(pm).toString(), ri.loadIcon(pm))
                count++
            }
        } catch (ex: Exception) {
            list.addView(Ui.label(this, "Could not load apps: " + ex.message, 13f, Color.WHITE))
        }
        if (count == 0) {
            val t = Ui.label(
                this,
                "Your phone is hiding the app list from Glow Up. Open Settings > Apps > Glow Up > Permissions and allow Installed apps, then come back. Until then, pick from these common apps:",
                13f,
                Ui.SOFT
            )
            t.setPadding(0, 0, 0, dp(10))
            list.addView(t)
            for (p in Blocked.DEFAULTS) addRow(p, p, null)
        }
    }

    private fun addRow(pkg: String, label: String, icon: Drawable?) {
        val row = LinearLayout(this)
        row.orientation = LinearLayout.HORIZONTAL
        row.gravity = Gravity.CENTER_VERTICAL
        row.setPadding(dp(12), dp(10), dp(12), dp(10))

        if (icon != null) {
            val iv = ImageView(this)
            iv.setImageDrawable(icon)
            row.addView(iv, LinearLayout.LayoutParams(dp(40), dp(40)))
        }

        val name = Ui.label(this, label, 16f, Color.WHITE, true)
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
EOF

python3 - <<'PY'
p = 'app/src/main/AndroidManifest.xml'
s = open(p, encoding='utf-8').read()
old = '    <queries>'
assert old in s, 'queries missing'
new = '''    <uses-permission android:name="android.permission.QUERY_ALL_PACKAGES"
        tools:ignore="QueryAllPackagesPermission" />
    <uses-permission android:name="com.android.permission.GET_INSTALLED_APPS" />

    <queries>'''
s = s.replace(old, new, 1)
open(p, 'w', encoding='utf-8').write(s)
PY
