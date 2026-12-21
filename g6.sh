set -e
P=com/glowup/app
mkdir -p app/src/main/java/$P

cat > app/src/main/java/$P/BlockActivity.kt <<'EOF'
package com.glowup.app

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.Gravity
import android.view.ViewGroup
import android.widget.LinearLayout

class BlockActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val pad = Ui.dp(this, 28)
        val layout = LinearLayout(this)
        layout.orientation = LinearLayout.VERTICAL
        layout.gravity = Gravity.CENTER
        layout.background = Ui.background()
        layout.setPadding(pad, pad, pad, pad)

        val kanji = Ui.label(this, "集中", 64f, Ui.CYAN, true)
        kanji.gravity = Gravity.CENTER
        val title = Ui.label(this, "LOCK IN  ⚡", 34f, Ui.PINK, true)
        title.gravity = Gravity.CENTER
        val sub = Ui.label(
            this,
            "This app is locked during your focus time.\nDoomscroll later. Glow up now. ✦",
            16f,
            Ui.SOFT
        )
        sub.gravity = Gravity.CENTER
        sub.setPadding(0, Ui.dp(this, 12), 0, Ui.dp(this, 32))

        val btn = Ui.label(this, "Back to Glow Up", 16f, Color.WHITE, true)
        btn.gravity = Gravity.CENTER
        btn.setPadding(pad, Ui.dp(this, 14), pad, Ui.dp(this, 14))
        btn.background = Ui.round(this, Ui.PINK, 20)
        btn.setOnClickListener {
            startActivity(Intent(this, MainActivity::class.java))
            finish()
        }

        layout.addView(kanji)
        layout.addView(title)
        layout.addView(sub)
        layout.addView(
            btn,
            LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            )
        )
        setContentView(layout)
    }

    override fun onBackPressed() {
        val home = Intent(Intent.ACTION_MAIN)
        home.addCategory(Intent.CATEGORY_HOME)
        home.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(home)
        finish()
    }
}
EOF
