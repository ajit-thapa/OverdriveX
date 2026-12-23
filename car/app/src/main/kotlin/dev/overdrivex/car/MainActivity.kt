package dev.overdrivex.car

import android.app.Activity
import android.os.Build
import android.os.Bundle
import android.widget.TextView
import dev.overdrivex.contract.Power
import dev.overdrivex.contract.Recording
import dev.overdrivex.contract.Status
import java.time.Instant

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.main)
        // Nothing reads the car yet, so every value is unknown.
        show(Status(observedAt = Instant.now().toString()))
        findViewById<TextView>(R.id.details).text = getString(
            R.string.details,
            "${Build.MANUFACTURER} ${Build.MODEL}",
            Build.VERSION.RELEASE,
            Build.DISPLAY,
        )
    }

    private fun show(status: Status) {
        findViewById<TextView>(R.id.readings).text = getString(
            R.string.reading_lines,
            getString(
                when (status.power) {
                    Power.ON -> R.string.on
                    Power.OFF -> R.string.off
                    Power.UNKNOWN -> R.string.unknown
                },
            ),
            status.batteryPercent?.let { getString(R.string.percent, it) } ?: getString(R.string.unknown),
            getString(
                when (status.recording) {
                    Recording.RECORDING -> R.string.recording
                    Recording.IDLE -> R.string.idle
                    Recording.UNAVAILABLE -> R.string.unavailable
                },
            ),
            status.location?.let { getString(R.string.coordinates, it.latitude, it.longitude) }
                ?: getString(R.string.unknown),
        )
    }
}
