package com.mobilenext.Milliways.model

import androidx.annotation.DrawableRes
import androidx.compose.ui.graphics.Color
import java.util.UUID

data class MenuItem(
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val description: String,
    val price: Double,
    val color: Color,
    @DrawableRes val imageRes: Int? = null
) {
    // the name as it appears in a link: "Soup of the Day" is milliways://menu/soup-of-the-day
    val slug: String get() = name.lowercase().replace(" ", "-")
}

fun formatPrice(value: Double): String = "₭%.2f".format(value)
