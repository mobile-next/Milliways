package com.mobilenext.Milliways.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class CouponServiceTest {
    private fun json(percentOff: String = "0", centsOff: String = "2000") =
        """{"name":"MARVIN","description":"off","percentOff":$percentOff,"centsOff":$centsOff}"""

    @Test
    fun buildsTheUrlInUpperCase() {
        assertEquals(
            "https://mobilewright.dev/samples/milliways/coupons/MARVIN.json",
            CouponService.urlFor("marvin")
        )
    }

    @Test
    fun refusesAnythingButAsciiLettersAndDigits() {
        val codes = listOf("", " ", "../x", "A/B", "A.B", "A B", "A?b", "A%2F", "MARVIN\n", "stra\u00dfe", "\u0661\u0662", "A".repeat(21))
        for (code in codes) {
            assertNull(code, CouponService.urlFor(code))
        }
    }

    @Test
    fun readsACoupon() {
        assertEquals(CouponResult.Found(Coupon("MARVIN", 0, 2000)), CouponService.parse(200, json()))
    }

    @Test
    fun onlyA404MeansTheCouponDoesNotExist() {
        assertEquals(CouponResult.Unknown, CouponService.parse(404, "<html></html>"))
        assertEquals(CouponResult.Failed, CouponService.parse(500, json()))
        assertEquals(CouponResult.Failed, CouponService.parse(204, ""))
    }

    @Test
    fun refusesABrokenCoupon() {
        val bodies = listOf(
            "", "<html></html>", "{}", "[]",
            json(percentOff = "101"), json(percentOff = "-1"), json(percentOff = "1.5"), json(percentOff = "\"20\""),
            json(centsOff = "-1"), json(centsOff = "null"), json(centsOff = "99999999999")
        )
        for (body in bodies) {
            assertEquals(body, CouponResult.Failed, CouponService.parse(200, body))
        }
    }

    @Test
    fun takesThePercentageThenTheCents() {
        assertEquals(2000L, Coupon("A", 0, 2000).discountInCents(3500))
        assertEquals(1750L, Coupon("A", 50, 0).discountInCents(3500))
        assertEquals(1850L, Coupon("A", 50, 100).discountInCents(3500))
        assertEquals(3500L, Coupon("A", 100, 0).discountInCents(3500))
        assertEquals(0L, Coupon("A", 50, 0).discountInCents(0))
        assertEquals(68L, Coupon("A", 15, 0).discountInCents(450)) // 67.5
    }
}
