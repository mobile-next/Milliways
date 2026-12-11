package com.mobilenext.Milliways.model

import org.junit.Assert.assertEquals
import org.junit.Test

class RestaurantTest {
    private fun nearestTo(latitude: Double, longitude: Double): String {
        val nearest = nearestRestaurant(latitude, longitude)
        return "${nearest.name}, ${formatDistance(nearest.distanceInKm(latitude, longitude))}"
    }

    @Test
    fun standingAtARestaurantIsLessThanAKilometreAway() {
        assertEquals("Milliways London, Less than 1 km away", nearestTo(51.5074, -0.1278))
        assertEquals("Milliways Groom Lake, Less than 1 km away", nearestTo(37.2514326, -115.8452064))
    }

    @Test
    fun picksTheClosestRestaurantInEachPartOfTheWorld() {
        assertEquals("Milliways London, 262 km away", nearestTo(53.4808, -2.2426)) // Manchester
        assertEquals("Milliways London, 770 km away", nearestTo(55.73511, 9.1309)) // Billund
        assertEquals("Milliways New York, 306 km away", nearestTo(42.3601, -71.0589)) // Boston
        assertEquals("Milliways Tokyo, 392 km away", nearestTo(34.6937, 135.5023)) // Osaka
        assertEquals("Milliways Sydney, 713 km away", nearestTo(-37.8136, 144.9631)) // Melbourne
        assertEquals("Milliways Groom Lake, 552 km away", nearestTo(37.4220, -122.0841)) // the Googleplex, an emulator's default
    }

    @Test
    fun measuresAcrossTheDateLineTheShortWay() {
        assertEquals("Milliways Sydney, 2982 km away", nearestTo(-43.95, -176.56)) // Chatham Islands
    }

    @Test
    fun handlesThePoles() {
        assertEquals("Milliways London, 4280 km away", nearestTo(90.0, 0.0))
        assertEquals("Milliways Sydney, 6242 km away", nearestTo(-90.0, 0.0))
    }

    @Test
    fun roundsToWholeKilometres() {
        assertEquals("Less than 1 km away", formatDistance(0.0))
        assertEquals("Less than 1 km away", formatDistance(0.99))
        assertEquals("1 km away", formatDistance(1.0))
        assertEquals("1 km away", formatDistance(1.49))
        assertEquals("2 km away", formatDistance(1.5))
        assertEquals("5570 km away", formatDistance(5570.2))
    }
}
