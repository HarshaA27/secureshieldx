package com.secureshieldx.secureshieldx

import android.Manifest
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.net.Inet4Address
import java.util.Locale

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.secureshieldx.app/scanner"
    private val VOICE_CHANNEL = "com.secureshieldx.app/voice"
    private val AUDIO_PERM_REQUEST_CODE = 4091
    private val WIFI_PERM_REQUEST_CODE = 4092
    private var speechRecognizer: SpeechRecognizer? = null
    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingVoiceResult: MethodChannel.Result? = null
    private var pendingWifiPermResult: MethodChannel.Result? = null
    private var pendingVoiceLocale: String = "en-US"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledApps" -> {
                    Thread {
                        try {
                            val appsList = getNativeInstalledApps()
                            runOnUiThread { result.success(appsList) }
                        } catch (e: Exception) {
                            runOnUiThread { result.error("SCAN_ERROR", e.message, null) }
                        }
                    }.start()
                }
                "getNetworkSecurityAudit" -> {
                    Thread {
                        try {
                            val networkInfo = getNativeNetworkSecurityAudit()
                            runOnUiThread { result.success(networkInfo) }
                        } catch (e: Exception) {
                            runOnUiThread { result.error("NETWORK_ERROR", e.message, null) }
                        }
                    }.start()
                }
                "getDeviceHealthAudit" -> {
                    Thread {
                        try {
                            val healthInfo = getNativeDeviceHealthAudit()
                            runOnUiThread { result.success(healthInfo) }
                        } catch (e: Exception) {
                            runOnUiThread { result.error("HEALTH_ERROR", e.message, null) }
                        }
                    }.start()
                }
                "openAppSettings" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName.isNullOrEmpty()) {
                        result.error("INVALID_ARG", "packageName is required", null)
                    } else {
                        try {
                            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_ERROR", e.message, null)
                        }
                    }
                }
                "uninstallApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName.isNullOrEmpty()) {
                        result.error("INVALID_ARG", "packageName is required", null)
                    } else {
                        try {
                            val intent = Intent(Intent.ACTION_DELETE).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("UNINSTALL_ERROR", e.message, null)
                        }
                    }
                }
                "openWifiSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_WIFI_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIFI_SETTINGS_ERROR", e.message, null)
                    }
                }
                "requestWifiPermissions" -> {
                    handleRequestWifiPermissions(result)
                }
                else -> result.notImplemented()
            }
        }

        tts = TextToSpeech(this) { status ->
            ttsReady = (status == TextToSpeech.SUCCESS)
            if (ttsReady) {
                tts?.language = Locale.US
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOICE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isVoiceAvailable" -> {
                    result.success(SpeechRecognizer.isRecognitionAvailable(this))
                }
                "startListening" -> {
                    val locale = call.argument<String>("locale") ?: "en-US"
                    handleStartListening(locale, result)
                }
                "stopListening" -> {
                    speechRecognizer?.stopListening()
                    result.success(true)
                }
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val rate = (call.argument<Double>("rate") ?: 1.0).toFloat()
                    if (ttsReady && text.isNotEmpty()) {
                        tts?.setSpeechRate(rate)
                        tts?.speak(text, TextToSpeech.QUEUE_FLUSH, null, "shield_tts")
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "stopSpeaking" -> {
                    tts?.stop()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handleStartListening(locale: String, result: MethodChannel.Result) {
        pendingVoiceResult?.error("CANCELLED", "Superseded by new voice session", null)
        pendingVoiceResult = null

        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED

        if (!granted) {
            pendingVoiceResult = result
            pendingVoiceLocale = locale
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.RECORD_AUDIO),
                AUDIO_PERM_REQUEST_CODE
            )
            return
        }

        beginSpeechRecognition(locale, result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == AUDIO_PERM_REQUEST_CODE) {
            val res = pendingVoiceResult
            pendingVoiceResult = null
            if (res != null) {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    beginSpeechRecognition(pendingVoiceLocale, res)
                } else {
                    res.error("PERMISSION_DENIED", "Microphone permission denied", null)
                }
            }
        } else if (requestCode == WIFI_PERM_REQUEST_CODE) {
            val res = pendingWifiPermResult
            pendingWifiPermResult = null
            if (res != null) {
                val anyGranted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
                res.success(anyGranted || hasWifiScanPermissions())
            }
        }
    }

    private fun hasWifiScanPermissions(): Boolean {
        val fineGranted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED
        val nearbyGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.NEARBY_WIFI_DEVICES
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
        return fineGranted && nearbyGranted
    }

    private fun handleRequestWifiPermissions(result: MethodChannel.Result) {
        if (hasWifiScanPermissions()) {
            result.success(true)
            return
        }
        pendingWifiPermResult?.success(false)
        pendingWifiPermResult = result

        val perms = mutableListOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            perms.add(Manifest.permission.NEARBY_WIFI_DEVICES)
        }
        ActivityCompat.requestPermissions(this, perms.toTypedArray(), WIFI_PERM_REQUEST_CODE)
    }

    private fun beginSpeechRecognition(locale: String, result: MethodChannel.Result) {
        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            result.error("UNAVAILABLE", "Speech recognition unavailable on this device", null)
            return
        }

        runOnUiThread {
            try {
                speechRecognizer?.destroy()
                val recognizer = SpeechRecognizer.createSpeechRecognizer(this)
                speechRecognizer = recognizer
                var settled = false

                recognizer.setRecognitionListener(object : RecognitionListener {
                    override fun onReadyForSpeech(params: Bundle?) {}
                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {}
                    override fun onBufferReceived(buffer: ByteArray?) {}
                    override fun onEndOfSpeech() {}
                    override fun onPartialResults(partialResults: Bundle?) {}
                    override fun onEvent(eventType: Int, params: Bundle?) {}

                    override fun onError(error: Int) {
                        if (!settled) {
                            settled = true
                            result.error("SPEECH_ERROR", "Speech error code $error", null)
                        }
                    }

                    override fun onResults(results: Bundle?) {
                        if (!settled) {
                            settled = true
                            val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                            val topText = matches?.firstOrNull() ?: ""
                            result.success(topText)
                        }
                    }
                })

                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
                    putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                }
                recognizer.startListening(intent)
            } catch (e: Exception) {
                result.error("VOICE_INIT_ERROR", e.message, null)
            }
        }
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        tts?.shutdown()
        super.onDestroy()
    }

    private fun getNativeInstalledApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val flags = PackageManager.GET_PERMISSIONS
        val packages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            pm.getInstalledPackages(flags)
        }

        val apps = mutableListOf<Map<String, Any?>>()
        for (pkgInfo in packages) {
            val appInfo = pkgInfo.applicationInfo ?: continue
            val isSystemApp = (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0
            val allowsCleartextTraffic = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                (appInfo.flags and ApplicationInfo.FLAG_USES_CLEARTEXT_TRAFFIC) != 0
            } else {
                true
            }
            val isDebuggable = (appInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0

            val appName = pm.getApplicationLabel(appInfo).toString()
            val packageName = pkgInfo.packageName
            val versionName = pkgInfo.versionName ?: "1.0.0"
            val requestedPermissions = pkgInfo.requestedPermissions?.toList() ?: emptyList<String>()
            val hasLaunchIntent = pm.getLaunchIntentForPackage(packageName) != null
            val isCameraApp = hasLaunchIntent && (
                appName.contains("camera", ignoreCase = true) ||
                packageName.contains("camera", ignoreCase = true)
            )

            val installerPackage = try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    pm.getInstallSourceInfo(packageName).installingPackageName
                } else {
                    @Suppress("DEPRECATION")
                    pm.getInstallerPackageName(packageName)
                }
            } catch (_: Exception) {
                null
            }

            val categoryLabel = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                ApplicationInfo.getCategoryTitle(this, appInfo.category)?.toString()
                    ?: if (isSystemApp) "System" else "Utilities"
            } else {
                if (isSystemApp) "System" else "Utilities"
            }

            val uid = appInfo.uid
            val rawRx = TrafficStats.getUidRxBytes(uid)
            val rawTx = TrafficStats.getUidTxBytes(uid)
            val rxBytes = if (rawRx == TrafficStats.UNSUPPORTED.toLong()) 0L else rawRx
            val txBytes = if (rawTx == TrafficStats.UNSUPPORTED.toLong()) 0L else rawTx

            val appData = mapOf(
                "appName" to appName,
                "packageName" to packageName,
                "versionName" to versionName,
                "isSystemApp" to isSystemApp,
                "requestedPermissions" to requestedPermissions,
                "firstInstallTime" to pkgInfo.firstInstallTime,
                "lastUpdateTime" to pkgInfo.lastUpdateTime,
                "installerPackage" to installerPackage,
                "category" to categoryLabel,
                "allowsCleartextTraffic" to allowsCleartextTraffic,
                "isDebuggable" to isDebuggable,
                "targetSdkVersion" to appInfo.targetSdkVersion,
                "rxBytes" to rxBytes,
                "txBytes" to txBytes,
                "hasLaunchIntent" to hasLaunchIntent,
                "isCameraApp" to isCameraApp
            )
            apps.add(appData)
        }
        return apps
    }

    private fun getNativeNetworkSecurityAudit(): Map<String, Any?> {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val activeNetwork = cm.activeNetwork
        val caps = activeNetwork?.let { cm.getNetworkCapabilities(it) }
        val linkProps = activeNetwork?.let { cm.getLinkProperties(it) }

        val isConnected = caps != null
        val isWifi = caps?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        val isCellular = caps?.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) == true
        val isEthernet = caps?.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) == true
        val isVpnActive = caps?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true
        val isValidated = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
        val isCaptivePortal = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_CAPTIVE_PORTAL) == true
        val isMetered = !(caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED) ?: true)

        val transportType = when {
            isVpnActive && isWifi -> "Wi-Fi + VPN"
            isVpnActive && isCellular -> "Cellular + VPN"
            isVpnActive -> "VPN Tunnel"
            isWifi -> "Wi-Fi"
            isCellular -> "Cellular"
            isEthernet -> "Ethernet"
            isConnected -> "Other Network"
            else -> "Offline"
        }

        val dnsServers = linkProps?.dnsServers?.mapNotNull { it.hostAddress } ?: emptyList()
        val localIp = linkProps?.linkAddresses
            ?.map { it.address }
            ?.firstOrNull { it is Inet4Address }
            ?.hostAddress ?: "Unavailable"
        val interfaceName = linkProps?.interfaceName ?: "none"
        val httpProxy = linkProps?.httpProxy?.let { "${it.host}:${it.port}" }
        val isPrivateDnsActive = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            linkProps?.isPrivateDnsActive == true
        } else {
            false
        }
        val privateDnsServer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            linkProps?.privateDnsServerName
        } else {
            null
        }

        var ssid = if (isWifi) "Connected Wi-Fi" else transportType
        var activeBssid = ""
        val nearbyWifiNetworks = mutableListOf<Map<String, Any?>>()
        val wifiPermissionGranted = hasWifiScanPermissions()
        val locationEnabled = try {
            val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                lm.isLocationEnabled
            } else {
                @Suppress("DEPRECATION")
                lm.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                    lm.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
            }
        } catch (_: Exception) {
            true
        }

        try {
            val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            @Suppress("DEPRECATION")
            val info = wm.connectionInfo
            val rawSsid = info?.ssid
            if (!rawSsid.isNullOrEmpty() && rawSsid != "<unknown ssid>") {
                ssid = rawSsid.replace("\"", "")
            }
            activeBssid = info?.bssid ?: ""

            if (wifiPermissionGranted) {
                try {
                    @Suppress("DEPRECATION")
                    wm.startScan()
                } catch (_: Exception) {}

                val scanList = try {
                    wm.scanResults ?: emptyList()
                } catch (_: Exception) {
                    emptyList()
                }

                // Deduplicate nearby Wi-Fi networks by SSID (or BSSID if hidden), keeping strongest signal
                val bestByKey = linkedMapOf<String, android.net.wifi.ScanResult>()
                for (sr in scanList) {
                    @Suppress("DEPRECATION")
                    val srSsid = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        sr.wifiSsid?.toString()?.replace("\"", "") ?: ""
                    } else {
                        sr.SSID ?: ""
                    }
                    val cleanSsid = srSsid.trim()
                    val key = if (cleanSsid.isNotEmpty()) cleanSsid else "hidden:${sr.BSSID}"
                    val existing = bestByKey[key]
                    if (existing == null || sr.level > existing.level) {
                        bestByKey[key] = sr
                    }
                }

                for ((_, sr) in bestByKey) {
                    @Suppress("DEPRECATION")
                    val rawName = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        sr.wifiSsid?.toString()?.replace("\"", "") ?: ""
                    } else {
                        sr.SSID ?: ""
                    }
                    val displaySsid = if (rawName.trim().isNotEmpty()) rawName.trim() else "Hidden Wi-Fi (${sr.BSSID})"
                    val isCurrent = (displaySsid == ssid) || (activeBssid.isNotEmpty() && activeBssid.equals(sr.BSSID, ignoreCase = true))
                    nearbyWifiNetworks.add(
                        mapOf(
                            "ssid" to displaySsid,
                            "bssid" to (sr.BSSID ?: "unknown"),
                            "capabilities" to (sr.capabilities ?: "[ESS]"),
                            "level" to sr.level,
                            "frequency" to sr.frequency,
                            "isCurrent" to isCurrent
                        )
                    )
                }
            }
        } catch (_: Exception) {}

        return mapOf(
            "isConnected" to isConnected,
            "transportType" to transportType,
            "ssid" to ssid,
            "isWifi" to isWifi,
            "isCellular" to isCellular,
            "isVpnActive" to isVpnActive,
            "isValidated" to isValidated,
            "isCaptivePortal" to isCaptivePortal,
            "isMetered" to isMetered,
            "dnsServers" to dnsServers,
            "privateDnsActive" to isPrivateDnsActive,
            "privateDnsServer" to privateDnsServer,
            "httpProxy" to httpProxy,
            "localIp" to localIp,
            "interfaceName" to interfaceName,
            "wifiPermissionGranted" to wifiPermissionGranted,
            "locationEnabled" to locationEnabled,
            "nearbyWifiNetworks" to nearbyWifiNetworks
        )
    }

    private fun getNativeDeviceHealthAudit(): Map<String, Any?> {
        val adbEnabled = try {
            Settings.Global.getInt(contentResolver, Settings.Global.ADB_ENABLED, 0) == 1
        } catch (_: Exception) {
            false
        }
        val devOptionsEnabled = try {
            Settings.Global.getInt(contentResolver, Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) == 1
        } catch (_: Exception) {
            false
        }
        val keyguard = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        val isDeviceSecure = keyguard.isDeviceSecure

        val suPaths = listOf(
            "/system/bin/su",
            "/system/xbin/su",
            "/sbin/su",
            "/system/app/Superuser.apk",
            "/data/local/xbin/su",
            "/data/local/bin/su"
        )
        val hasSuBinary = suPaths.any { File(it).exists() }
        val buildTags = Build.TAGS ?: "release-keys"
        val isTestKeys = buildTags.contains("test-keys")

        val securityPatch = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Build.VERSION.SECURITY_PATCH
        } else {
            "Legacy"
        }

        return mapOf(
            "model" to Build.MODEL,
            "manufacturer" to Build.MANUFACTURER,
            "osVersion" to Build.VERSION.RELEASE,
            "sdkInt" to Build.VERSION.SDK_INT,
            "securityPatch" to securityPatch,
            "buildTags" to buildTags,
            "isTestKeys" to isTestKeys,
            "hasSuBinary" to hasSuBinary,
            "adbEnabled" to adbEnabled,
            "devOptionsEnabled" to devOptionsEnabled,
            "isDeviceSecure" to isDeviceSecure
        )
    }
}
