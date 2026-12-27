//
//  OrderManager.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI
import Combine

struct OrderItem: Identifiable {
    let id = UUID()
    let menuItem: MenuItem
    var quantity: Int

    var totalPrice: Double {
        Double(quantity) * menuItem.price
    }
}

class OrderManager: ObservableObject {
    @Published var items: [OrderItem] = []
    @Published private(set) var couponDiscountInCents = 0
    @Published private(set) var appliedCouponCode: String? = nil
    @Published private(set) var couponError: String? = nil
    @Published private(set) var isCheckingCoupon = false
    @Published private(set) var kitchenNote: String? = nil

    private var couponTask: URLSessionDataTask?
    // tells a late answer from the current one
    private var couponRequest = 0

    var totalPrice: Double {
        items.reduce(0) { $0 + $1.totalPrice }
    }

    // Coupon discount is frozen when applied — does not update if cart changes
    var finalTotalInCents: Int {
        totalInCents - couponDiscountInCents
    }

    var finalTotal: Double {
        Double(finalTotalInCents) / 100
    }

    var couponDiscount: Double {
        Double(couponDiscountInCents) / 100
    }

    private var totalInCents: Int {
        Int((totalPrice * 100).rounded())
    }

    var totalQuantity: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    func addItem(_ item: MenuItem, quantity: Int) {
        items.append(OrderItem(menuItem: item, quantity: quantity))
    }

    func removeItem(at index: Int) {
        items.remove(at: index)
    }

    // Looks the coupon up online; the discount or an error shows up once the answer arrives
    func applyCoupon(_ code: String) {
        cancelCouponRequest()
        guard let url = CouponService.url(for: code) else {
            couponError = "Invalid coupon code"
            return
        }
        isCheckingCoupon = true
        let request = couponRequest
        couponTask = CouponService.fetch(url) { [weak self] result in
            guard let self, request == self.couponRequest else {
                return
            }
            self.isCheckingCoupon = false
            self.finishCoupon(result)
        }
    }

    private func finishCoupon(_ result: CouponResult) {
        switch result {
        case .found(let coupon):
            let discount = coupon.discountInCents(totalInCents: totalInCents)
            guard discount > 0 else {
                couponError = "This coupon takes nothing off your order"
                return
            }
            couponDiscountInCents = discount
            appliedCouponCode = coupon.name
        case .unknown:
            couponError = "Invalid coupon code"
        case .failed:
            couponError = "Couldn't check the coupon. Try again."
        }
    }

    private func cancelCouponRequest() {
        couponRequest += 1
        couponTask?.cancel()
        couponTask = nil
        isCheckingCoupon = false
        couponError = nil
    }

    // An empty note removes it
    func saveKitchenNote(_ note: String) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        kitchenNote = trimmed.isEmpty ? nil : trimmed
    }

    func clearOrder() {
        cancelCouponRequest()
        items.removeAll()
        couponDiscountInCents = 0
        appliedCouponCode = nil
        kitchenNote = nil
    }
}
