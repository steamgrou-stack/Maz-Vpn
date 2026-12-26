package com.mazvpn.spain_vpn
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.wireguard.android.backend.GoBackend
import com.wireguard.android.backend.Tunnel
import com.wireguard.android.config.Config
import java.io.ByteArrayInputStream
class MainActivity: FlutterActivity() {
    private val CHANNEL = "mazvpn/wireguard"
    private var backend: GoBackend? = null
    private var tunnel: Tunnel? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "connect" -> {
                    try {
                        val configStr = call.argument<String>("config")!!
                        backend = GoBackend(applicationContext)
                        tunnel = object : Tunnel { override fun getName() = "MazSpain"; override fun onStateChange(state: Tunnel.State) {} }
                        val config = Config.parse(ByteArrayInputStream(configStr.toByteArray()))
                        backend?.setState(tunnel, Tunnel.State.UP, config)
                        result.success("connected")
                    } catch (e: Exception) { result.error("ERR", e.message, null) }
                }
                "disconnect" -> {
                    try { backend?.setState(tunnel, Tunnel.State.DOWN, null); result.success("disconnected") } catch (e: Exception) { result.error("ERR", e.message, null) }
                }
                else -> result.notImplemented()
            }
        }
    }
}
