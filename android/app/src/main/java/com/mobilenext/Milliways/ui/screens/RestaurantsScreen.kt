package com.mobilenext.Milliways.ui.screens

import android.Manifest
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.testTagsAsResourceId
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import com.mobilenext.Milliways.model.formatDistance
import com.mobilenext.Milliways.model.nearestRestaurant
import com.mobilenext.Milliways.model.restaurants
import com.mobilenext.Milliways.ui.theme.MilliwaysOrange

private enum class NearestState { IDLE, LOCATING, LOCATED, LOCATION_OFF }

private const val LOCATION_UPDATE_INTERVAL_MS = 1000L

@OptIn(ExperimentalComposeUiApi::class)
@Composable
fun RestaurantsScreen(onBack: () -> Unit) {
    val context = LocalContext.current
    val locationManager = remember { context.getSystemService(LocationManager::class.java) }

    var state by remember { mutableStateOf(NearestState.IDLE) }
    var lastLocation by remember { mutableStateOf<Location?>(null) }

    val listener = remember {
        object : LocationListener {
            override fun onLocationChanged(location: Location) {
                lastLocation = location
                state = NearestState.LOCATED
            }

            override fun onProviderDisabled(provider: String) {
                state = NearestState.LOCATION_OFF
            }

            override fun onProviderEnabled(provider: String) {
                if (state == NearestState.LOCATION_OFF) {
                    state = NearestState.LOCATING
                }
            }
        }
    }

    // keeps reporting new locations until the screen is left. The permission is "while using the app",
    // so the system also stops sending them when the app goes to the background
    fun startLocationUpdates() {
        val fineGranted = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (!fineGranted && !coarseGranted) {
            state = NearestState.LOCATION_OFF
            return
        }
        if (!locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
            state = NearestState.LOCATION_OFF
            return
        }
        state = NearestState.LOCATING
        try {
            locationManager.requestLocationUpdates(
                LocationManager.GPS_PROVIDER,
                LOCATION_UPDATE_INTERVAL_MS,
                0f,
                ContextCompat.getMainExecutor(context),
                listener
            )
        } catch (e: SecurityException) {
            // the permission can be taken away between the check above and this call
            state = NearestState.LOCATION_OFF
        }
    }

    val permissionLauncher = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        startLocationUpdates()
    }

    fun useMyLocation() {
        val granted = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            startLocationUpdates()
        } else {
            permissionLauncher.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION))
        }
    }

    DisposableEffect(Unit) {
        onDispose { locationManager.removeUpdates(listener) }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .statusBarsPadding()
            // dialogs are their own window, so expose test tags as resource ids here too
            .semantics { testTagsAsResourceId = true }
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.fillMaxWidth().padding(4.dp)
        ) {
            IconButton(onClick = onBack) {
                Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
            }
            Text("Find a Restaurant", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
        }

        Column(
            verticalArrangement = Arrangement.spacedBy(12.dp),
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(16.dp)
        ) {
            RestaurantsSectionHeader("Nearest to you")
            val location = lastLocation
            if (state == NearestState.LOCATED && location != null) {
                val nearest = nearestRestaurant(location.latitude, location.longitude)
                Text(nearest.name, fontWeight = FontWeight.SemiBold, modifier = Modifier.testTag("nearest-name"))
                Text(
                    formatDistance(nearest.distanceInKm(location.latitude, location.longitude)),
                    color = MilliwaysOrange,
                    modifier = Modifier.testTag("nearest-distance")
                )
            } else {
                Text(
                    when (state) {
                        NearestState.LOCATING -> "Finding your location..."
                        NearestState.LOCATION_OFF -> "Location is off"
                        else -> "See which Milliways is closest to you"
                    },
                    modifier = Modifier.testTag("nearest-status")
                )
                if (state == NearestState.LOCATION_OFF) {
                    Text(
                        "Allow location access for Milliways in Settings to find the nearest restaurant",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                TextButton(
                    onClick = { useMyLocation() },
                    enabled = state != NearestState.LOCATING,
                    modifier = Modifier.testTag("use-my-location")
                ) {
                    Icon(Icons.Filled.LocationOn, contentDescription = null, tint = MilliwaysOrange)
                    Spacer(modifier = Modifier.width(8.dp))
                    Text("Use my location", color = MilliwaysOrange)
                }
            }
            Text(
                "Your location is only used on this device to measure the distance. It is never sent anywhere.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )

            RestaurantsSectionHeader("All restaurants")
            restaurants.forEach { restaurant ->
                Text(restaurant.name)
            }
        }
    }
}

@Composable
private fun RestaurantsSectionHeader(title: String) {
    Text(
        title,
        style = MaterialTheme.typography.labelLarge,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
        modifier = Modifier.padding(top = 8.dp)
    )
}
