package com.trancore.mineplayer

import android.content.Context
import android.media.AudioManager
import android.os.Build
import android.app.PictureInPictureParams
import android.util.Rational
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "com.trancore.mineplayer/brightness")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBrightness" -> {
                        val brightness = window.attributes.screenBrightness
                        result.success(
                            if (brightness < 0) 0.5 else brightness.toDouble(),
                        )
                    }
                    "setBrightness" -> {
                        val brightness = call.argument<Double>("brightness") ?: 0.5
                        val params = window.attributes
                        params.screenBrightness =
                            brightness.toFloat().coerceIn(0.01f, 1f)
                        window.attributes = params
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager

        MethodChannel(messenger, "com.trancore.mineplayer/volume")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getVolume" -> {
                        val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                        if (max <= 0) {
                            result.success(0.0)
                            return@setMethodCallHandler
                        }
                        val current = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
                        result.success(current.toDouble() / max.toDouble())
                    }
                    "setVolume" -> {
                        val volume = call.argument<Double>("volume") ?: 0.0
                        val max = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
                        val index = (volume.coerceIn(0.0, 1.0) * max).roundToInt()
                        audioManager.setStreamVolume(
                            AudioManager.STREAM_MUSIC,
                            index,
                            0,
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(messenger, "com.trancore.mineplayer/pip")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> {
                        result.success(
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                                packageManager.hasSystemFeature(
                                    android.content.pm.PackageManager.FEATURE_PICTURE_IN_PICTURE,
                                ),
                        )
                    }
                    "enter" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val width = call.argument<Int>("width") ?: 16
                        val height = call.argument<Int>("height") ?: 9
                        val ratio = Rational(
                            width.coerceAtLeast(1),
                            height.coerceAtLeast(1),
                        )
                        val params = PictureInPictureParams.Builder()
                            .setAspectRatio(ratio)
                            .build()
                        val entered = enterPictureInPictureMode(params)
                        result.success(entered)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
