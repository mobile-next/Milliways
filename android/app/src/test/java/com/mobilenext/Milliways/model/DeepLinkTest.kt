package com.mobilenext.Milliways.model

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class DeepLinkTest {
    @Test
    fun opensTheMenu() {
        assertEquals(DeepLink.Menu, DeepLink.parse("milliways://menu"))
    }

    @Test
    fun opensADishWithOneServingByDefault() {
        assertEquals(DeepLink.MenuItem("coffee", 1), DeepLink.parse("milliways://menu/coffee"))
    }

    @Test
    fun opensADishWithTheQuantityFromTheLink() {
        assertEquals(DeepLink.MenuItem("green-salad", 3), DeepLink.parse("milliways://menu/green-salad?quantity=3"))
    }

    @Test
    fun ignoresAQuantityThatIsNotANumberBetween1And99() {
        assertEquals(DeepLink.MenuItem("coffee", 1), DeepLink.parse("milliways://menu/coffee?quantity=0"))
        assertEquals(DeepLink.MenuItem("coffee", 1), DeepLink.parse("milliways://menu/coffee?quantity=100"))
        assertEquals(DeepLink.MenuItem("coffee", 1), DeepLink.parse("milliways://menu/coffee?quantity=lots"))
    }

    @Test
    fun aDishNameWithStrangeCharactersLandsOnTheMenu() {
        assertEquals(DeepLink.Menu, DeepLink.parse("milliways://menu/caf%C3%A9"))
    }

    @Test
    fun opensTheOrderWithAndWithoutACoupon() {
        assertEquals(DeepLink.Order(null), DeepLink.parse("milliways://order"))
        assertEquals(DeepLink.Order("MARVIN"), DeepLink.parse("milliways://order?coupon=MARVIN"))
    }

    @Test
    fun dropsACouponThatIsNotLettersAndDigits() {
        assertEquals(DeepLink.Order(null), DeepLink.parse("milliways://order?coupon=%3Cscript%3E"))
        assertEquals(DeepLink.Order(null), DeepLink.parse("milliways://order?coupon=AAAAAAAAAAAAAAAAAAAAA"))
    }

    @Test
    fun opensTheAccountAndTheAllergenGuide() {
        assertEquals(DeepLink.Account, DeepLink.parse("milliways://account"))
        assertEquals(DeepLink.Allergens, DeepLink.parse("milliways://allergens"))
    }

    @Test
    fun refusesEverythingElse() {
        assertNull(DeepLink.parse(null))
        assertNull(DeepLink.parse("not a link"))
        assertNull(DeepLink.parse("https://menu/coffee"))
        assertNull(DeepLink.parse("milliways://unknown"))
        assertNull(DeepLink.parse("milliways://allergens/https://example.com"))
        assertNull(DeepLink.parse("milliways://menu/coffee/extra"))
        assertNull(DeepLink.parse("milliways://menu/..%2F..%2Fetc"))
    }
}
