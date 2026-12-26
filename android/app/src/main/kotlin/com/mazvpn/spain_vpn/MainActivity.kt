package com.mazvpn.spain_vpn

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import com.wireguard.android.backend.GoBackend
import com.wireguard.android.backend.Tunnel
import com.wireguard.config.Config
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.StringReader
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {

    private val channelName = "mazvpn/wireguard"
    private lateinit var backend: GoBackend
    private var pendingResult: MethodChannel.Result? = null
    private var pendingConfig: String? = null

    private val tunnel = object : Tunnel {
        override fun getName(): String = "MazSpain"
        override fun onStateChange(newState: Tunnel.State) {}
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        backend = GoBackend(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "connect" -> {
                        val configText = call.argument<String>("config")
                        if (configText.isNullOrEmpty()) {
                            result.error("NO_CONFIG", "Config is empty", null)
                            return@setMethodCallHandler
                        }

                        val prepareIntent = VpnService.prepare(this)
                        if (prepareIntent != null) {
                            pendingResult = result
                            pendingConfig = configText
                            startActivityForResult(prepareIntent, 1001)
                        } else {
                            startTunnel(configText, result)
                        }
                    }

                    "disconnect" -> {
                        thread {
                            try {
                                backend.setState(tunnel, Tunnel.State.DOWN, null)
                                runOnUiThread { result.success("disconnected") }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("ERR", e.message, null)
                                }
                            }
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun startTunnel(configText: String, result: MethodChannel.Result) {
        thread {
            try {
                val config = Config.parse(
                    BufferedReader(StringReader(configText))
                )
                backend.setState(tunnel, Tunnel.State.UP, config)
                runOnUiThread { result.success("connected") }
            } catch (e: Exception) {
                runOnUiThread {
                    result.error("ERR", e.message, null)
                }
            }
        }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == 1001) {
            val result = pendingResult
            val configText = pendingConfig

            pendingResult = null
            pendingConfig = null

            if (result == null || configText == null) return

            if (resultCode == Activity.RESULT_OK) {
                startTunnel(configText, result)
            } else {
                result.error("PERMISSION_DENIED", "VPN permission denied", null)
            }
        }
    }
}
