package com.mobilenext.Milliways.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshots.SnapshotStateList
import androidx.compose.runtime.mutableStateListOf
import java.util.UUID
import kotlin.math.roundToLong
import okhttp3.Call

data class OrderItem(
    val menuItem: MenuItem,
    var quantity: Int,
    val id: String = UUID.randomUUID().toString()
) {
    val totalPrice: Double get() = quantity * menuItem.price
}

class OrderManager {
    val items: SnapshotStateList<OrderItem> = mutableStateListOf()
    private var couponDiscountInCents by mutableStateOf(0L)
    var appliedCouponCode: String? by mutableStateOf(null)
        private set
    var couponError: String? by mutableStateOf(null)
        private set
    var isCheckingCoupon by mutableStateOf(false)
        private set
    var kitchenNote: String? by mutableStateOf(null)
        private set

    private var couponCall: Call? = null

    // tells a late answer from the current one
    private var couponRequest = 0

    val totalPrice: Double get() = items.sumOf { it.totalPrice }

    // Coupon discount is frozen when applied — does not update if cart changes
    val finalTotalInCents: Long get() = totalInCents - couponDiscountInCents

    val finalTotal: Double get() = finalTotalInCents / 100.0

    val couponDiscount: Double get() = couponDiscountInCents / 100.0

    private val totalInCents: Long get() = (totalPrice * 100).roundToLong()

    val totalQuantity: Int get() = items.sumOf { it.quantity }

    fun addItem(item: MenuItem, quantity: Int) {
        items.add(OrderItem(item, quantity))
    }

    fun removeItem(id: String) {
        items.removeAll { it.id == id }
    }

    // Looks the coupon up online; the discount or an error shows up once the answer arrives
    fun applyCoupon(code: String) {
        cancelCouponRequest()
        val url = CouponService.urlFor(code)
        if (url == null) {
            couponError = "Invalid coupon code"
            return
        }
        isCheckingCoupon = true
        val request = couponRequest
        couponCall = CouponService.fetch(url) { result ->
            if (request == couponRequest) {
                isCheckingCoupon = false
                finishCoupon(result)
            }
        }
    }

    private fun finishCoupon(result: CouponResult) {
        when (result) {
            is CouponResult.Found -> {
                val discount = result.coupon.discountInCents(totalInCents)
                if (discount > 0) {
                    couponDiscountInCents = discount
                    appliedCouponCode = result.coupon.name
                } else {
                    couponError = "This coupon takes nothing off your order"
                }
            }
            CouponResult.Unknown -> couponError = "Invalid coupon code"
            CouponResult.Failed -> couponError = "Couldn't check the coupon. Try again."
        }
    }

    private fun cancelCouponRequest() {
        couponRequest++
        couponCall?.cancel()
        couponCall = null
        isCheckingCoupon = false
        couponError = null
    }

    // An empty note removes it
    fun saveKitchenNote(note: String) {
        kitchenNote = note.trim().ifEmpty { null }
    }

    fun clearOrder() {
        cancelCouponRequest()
        items.clear()
        couponDiscountInCents = 0
        appliedCouponCode = null
        kitchenNote = null
    }
}
