package com.mobilenext.Milliways.model

import java.net.URI
import java.net.URISyntaxException
import java.net.URLDecoder

// A parsed milliways:// link. Links come from outside the app, so a link is only
// ever turned into one of these known routes; nothing from it is used as a URL or a path.
sealed interface DeepLink {
    data object Menu : DeepLink
    data class MenuItem(val slug: String, val quantity: Int) : DeepLink
    data class Order(val coupon: String?) : DeepLink
    data object Account : DeepLink
    data object Allergens : DeepLink

    companion object {
        const val SCHEME = "milliways"
        const val MAX_QUANTITY = 99

        private val SLUG = Regex("[a-z0-9-]{1,40}")
        private val COUPON = Regex("[A-Za-z0-9]{1,20}")

        fun parse(link: String?): DeepLink? {
            val uri = toUri(link) ?: return null
            if (!uri.scheme.equals(SCHEME, ignoreCase = true)) {
                return null
            }
            val host = uri.host?.lowercase() ?: return null
            val path = uri.path.orEmpty().split("/").filter { it.isNotEmpty() }
            val query = queryParameters(uri)

            return when {
                host == "menu" && path.isEmpty() -> Menu
                host == "menu" && path.size == 1 -> menuItem(path[0].lowercase(), query)
                host == "order" && path.isEmpty() -> Order(coupon(query))
                host == "account" && path.isEmpty() -> Account
                host == "allergens" && path.isEmpty() -> Allergens
                else -> null
            }
        }

        private fun toUri(link: String?): URI? {
            if (link == null) {
                return null
            }
            return try {
                URI(link)
            } catch (e: URISyntaxException) {
                null
            }
        }

        private fun queryParameters(uri: URI): Map<String, String> {
            val query = uri.rawQuery ?: return emptyMap()
            return query.split("&")
                .filter { it.contains("=") }
                .associate { it.substringBefore("=") to decode(it.substringAfter("=")) }
        }

        private fun decode(value: String): String {
            return try {
                URLDecoder.decode(value, "UTF-8")
            } catch (e: IllegalArgumentException) {
                ""
            }
        }

        // a slug that is not a real dish still lands on the menu, like a product page that no longer exists
        private fun menuItem(slug: String, query: Map<String, String>): DeepLink {
            if (!SLUG.matches(slug)) {
                return Menu
            }
            return MenuItem(slug, quantity(query))
        }

        private fun quantity(query: Map<String, String>): Int {
            val quantity = query["quantity"]?.toIntOrNull() ?: return 1
            if (quantity !in 1..MAX_QUANTITY) {
                return 1
            }
            return quantity
        }

        private fun coupon(query: Map<String, String>): String? {
            val code = query["coupon"] ?: return null
            if (!COUPON.matches(code)) {
                return null
            }
            return code
        }
    }
}
