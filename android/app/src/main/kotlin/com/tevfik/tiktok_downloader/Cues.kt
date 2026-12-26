package com.tevfik.tiktok_downloader

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.provider.Settings

/**
 * How the moments of the app sound and feel. The names are those of `Cue` in
 * device_service.dart; tool/make_sounds.py makes the sounds.
 */
class Cues(private val context: Context) {
    companion object {
        /** For what only consists of waits and vibrations, in milliseconds. */
        val DONE_PATTERN = longArrayOf(0, 25, 90, 45)
        private val PROBLEM_PATTERN = longArrayOf(0, 45, 90, 45)

        // The volume of these is that of the phone's own clicks, so that they
        // are silent when the phone is, and leave music alone.
        val SOUND: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()

        val NOTIFICATION_SOUND: AudioAttributes = AudioAttributes.Builder(SOUND)
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .build()
    }

    private val pool = SoundPool.Builder().setMaxStreams(3).setAudioAttributes(SOUND).build()
    private val sounds = mapOf(
        "select" to R.raw.cue_select,
        "deselect" to R.raw.cue_deselect,
        "found" to R.raw.cue_found,
        "start" to R.raw.cue_start,
        "done" to R.raw.cue_done,
        "problem" to R.raw.cue_problem
    ).mapValues { (_, file) -> pool.load(context, file, 1) }

    fun play(cue: String, sound: Boolean, haptic: Boolean) {
        if (sound) sounds[cue]?.let { pool.play(it, 1f, 1f, 1, 0, 1f) }
        if (haptic) vibrate(cue)
    }

    fun release() = pool.release()

    @Suppress("DEPRECATION")
    private fun vibrate(cue: String) {
        val vibrator = context.getSystemService(Vibrator::class.java) ?: return
        val allowed = Settings.System.getInt(
            context.contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1
        ) != 0
        // Many tablets cannot vibrate.
        if (!allowed || !vibrator.hasVibrator()) return

        val pattern = when (cue) {
            "done" -> DONE_PATTERN
            "problem" -> PROBLEM_PATTERN
            "select", "deselect" -> longArrayOf(0, 12)
            else -> longArrayOf(0, 25)
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            vibrator.vibrate(pattern, -1)
            return
        }
        // Where there is one, the phone's own click feels better.
        val effect = when {
            Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || pattern.size > 2 ->
                VibrationEffect.createWaveform(pattern, -1)
            cue == "select" || cue == "deselect" ->
                VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK)
            else -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_CLICK)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            vibrator.vibrate(
                effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH)
            )
        } else {
            vibrator.vibrate(effect, SOUND)
        }
    }
}
