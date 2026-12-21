set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat > app/src/main/java/$P/MainActivity.kt <<'EOF'
package com.glowup.app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.ViewGroup
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import java.util.Calendar

class MainActivity : Activity() {
    private var day = 0
    private var slots: MutableSet<Int> = HashSet()
    private lateinit var list: LinearLayout
    private lateinit var scroll: ScrollView
    private lateinit var status: TextView
    private lateinit var master: TextView
    private val tabs = ArrayList<TextView>()
    private val handler = Handler(Looper.getMainLooper())
    private val ticker = object : Runnable {
        override fun run() {
            refreshStatus()
            handler.postDelayed(this, 20000)
        }
    }

    private fun dp(v: Int): Int = Ui.dp(this, v)

    private fun margin(l: Int, t: Int, r: Int, b: Int): LinearLayout.LayoutParams {
        val lp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
        )
        lp.setMargins(dp(l), dp(t), dp(r), dp(b))
        return lp
    }

    private fun weight(): LinearLayout.LayoutParams {
        val lp = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
        lp.setMargins(dp(3), 0, dp(3), 0)
        return lp
    }

    private fun action(text: String, run: () -> Unit): TextView {
        val t = Ui.label(this, text, 13f, Ui.CYAN, true)
        t.gravity = Gravity.CENTER
        t.setPadding(0, dp(10), 0, dp(10))
        t.background = Ui.round(this, Ui.CARD, 12, Ui.CYAN)
        t.setOnClickListener { run() }
        return t
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= 33) {
            requestPermissions(arrayOf("android.permission.POST_NOTIFICATIONS"), 1)
        }
        slots = Schedule.load(this)
        day = Calendar.getInstance().get(Calendar.DAY_OF_WEEK) - 1

        val root = LinearLayout(this)
        root.orientation = LinearLayout.VERTICAL
        root.background = Ui.background()
        root.setPadding(dp(16), dp(12), dp(16), dp(12))

        root.addView(Ui.label(this, "GLOW UP  ✦", 32f, Ui.PINK, true))
        root.addView(Ui.label(this, "集中 · FOCUS MODE", 14f, Ui.CYAN))
        val quote = Ui.label(this, Ui.QUOTES.random(), 13f, Ui.SOFT)
        quote.setPadding(0, dp(4), 0, dp(10))
        root.addView(quote)

        status = Ui.label(this, "", 15f, Color.WHITE, true)
        status.setPadding(dp(16), dp(14), dp(16), dp(14))
        root.addView(status, margin(0, 0, 0, 10))

        val tabRow = LinearLayout(this)
        tabRow.orientation = LinearLayout.HORIZONTAL
        for (d in 0 until 7) {
            val t = Ui.label(this, Schedule.DAYS[d], 13f, Color.WHITE, true)
            t.gravity = Gravity.CENTER
            t.setPadding(0, dp(8), 0, dp(8))
            t.setOnClickListener {
                day = d
                buildList()
            }
            tabRow.addView(t, weight())
            tabs.add(t)
        }
        root.addView(tabRow, margin(0, 0, 0, 8))

        val actions = LinearLayout(this)
        actions.orientation = LinearLayout.HORIZONTAL
        actions.addView(action("All day") { fillDay(true) }, weight())
        actions.addView(action("Clear day") { fillDay(false) }, weight())
        actions.addView(action("Copy to all days") { copyDay() }, weight())
        root.addView(actions, margin(0, 0, 0, 8))

        scroll = ScrollView(this)
        list = LinearLayout(this)
        list.orientation = LinearLayout.VERTICAL
        scroll.addView(list)
        root.addView(scroll, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))

        master = Ui.label(this, "", 16f, Color.WHITE, true)
        master.gravity = Gravity.CENTER
        master.setPadding(dp(16), dp(16), dp(16), dp(16))
        master.setOnClickListener { onMaster() }
        root.addView(master, margin(0, 10, 0, 0))

        setContentView(root)
        buildList()
        scroll.post { scroll.scrollTo(0, dp(52) * 12) }
        if (autoOn()) Auto.start(this)
    }

    override fun onResume() {
        super.onResume()
        updateMaster()
        handler.removeCallbacks(ticker)
        handler.post(ticker)
    }

    override fun onPause() {
        handler.removeCallbacks(ticker)
        super.onPause()
    }
EOF
