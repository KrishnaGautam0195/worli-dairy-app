package com.worlidairy.worli_dairy_app

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val locationChannelName = "com.worlidairy.worli_dairy_app/rider_location"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            locationChannelName,
        ).setMethodCallHandler { call, result ->
            if (call.method == "getCurrentLocation") {
                handleGetCurrentLocation(result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun handleGetCurrentLocation(result: MethodChannel.Result) {
        val hasFine = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        val hasCoarse = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED

        if (!hasFine && !hasCoarse) {
            result.error("PERMISSION_DENIED", "Location permission has not been granted.", null)
            return
        }

        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (locationManager == null) {
            result.error("UNAVAILABLE", "Location service is unavailable on this device.", null)
            return
        }

        val gpsEnabled = runCatching {
            locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)
        }.getOrDefault(false)
        val networkEnabled = runCatching {
            locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        }.getOrDefault(false)

        if (!gpsEnabled && !networkEnabled) {
            result.error(
                "LOCATION_DISABLED",
                "Location services are turned off. Please turn on GPS and retry.",
                null,
            )
            return
        }

        val provider = when {
            hasFine && gpsEnabled -> LocationManager.GPS_PROVIDER
            networkEnabled -> LocationManager.NETWORK_PROVIDER
            else -> LocationManager.PASSIVE_PROVIDER
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                locationManager.getCurrentLocation(
                    provider,
                    null,
                    Executors.newSingleThreadExecutor(),
                ) { location ->
                    runOnUiThread {
                        if (location != null) {
                            result.success(locationToMap(location))
                        } else {
                            deliverLastKnownFallback(locationManager, result)
                        }
                    }
                }
                return
            } catch (_: SecurityException) {
                result.error("PERMISSION_DENIED", "Location permission denied.", null)
                return
            } catch (_: Exception) {
                // Fall through to last known location fallback.
            }
        }

        deliverLastKnownFallback(locationManager, result)
    }

    private fun deliverLastKnownFallback(
        locationManager: LocationManager,
        result: MethodChannel.Result,
    ) {
        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
            LocationManager.PASSIVE_PROVIDER,
        )
        var best: Location? = null
        for (p in providers) {
            val loc = runCatching { locationManager.getLastKnownLocation(p) }.getOrNull()
            if (loc != null && (best == null || loc.time > best.time)) {
                best = loc
            }
        }

        if (best != null) {
            result.success(locationToMap(best))
        } else {
            result.error(
                "LOCATION_UNAVAILABLE",
                "Unable to determine GPS coordinates yet. Ensure clear sky view or use Photo Proof.",
                null,
            )
        }
    }

    private fun locationToMap(location: Location): Map<String, Any> {
        return mapOf(
            "latitude" to location.latitude,
            "longitude" to location.longitude,
            "accuracy" to location.accuracy.toDouble(),
            "timestampMs" to location.time,
        )
    }
}
