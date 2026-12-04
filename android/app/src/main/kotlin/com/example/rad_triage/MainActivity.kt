package com.example.rad_triage

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        NativeSplashOverlay(this, R.drawable.splash_bg, holdDurationMs = 2000L).show()
    }
}
