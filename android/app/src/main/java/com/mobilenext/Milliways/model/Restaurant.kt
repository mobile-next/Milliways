package com.mobilenext.Milliways.model

import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

private const val EARTH_RADIUS_KM = 6371.0

data class Restaurant(val name: String, val latitude: Double, val longitude: Double) {
    // great-circle distance on a round Earth, the same formula as the iOS app so both show the same number
    fun distanceInKm(latitude: Double, longitude: Double): Double {
        val latitudeDelta = Math.toRadians(latitude - this.latitude)
        val longitudeDelta = Math.toRadians(longitude - this.longitude)
        val a = sin(latitudeDelta / 2).pow(2) +
            cos(Math.toRadians(this.latitude)) * cos(Math.toRadians(latitude)) * sin(longitudeDelta / 2).pow(2)
        return 2 * EARTH_RADIUS_KM * asin(min(1.0, sqrt(a)))
    }
}

val restaurants = listOf(
    Restaurant("Milliways London", 51.5074, -0.1278),
    Restaurant("Milliways New York", 40.7128, -74.0060),
    Restaurant("Milliways Tokyo", 35.6762, 139.6503),
    Restaurant("Milliways Sydney", -33.8688, 151.2093),
    Restaurant("Milliways Groom Lake", 37.2514326, -115.8452064)
)

fun nearestRestaurant(latitude: Double, longitude: Double): Restaurant =
    restaurants.minBy { it.distanceInKm(latitude, longitude) }

fun formatDistance(km: Double): String {
    if (km < 1) {
        return "Less than 1 km away"
    }
    return "${km.roundToInt()} km away"
}
