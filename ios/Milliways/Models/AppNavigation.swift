//
//  AppNavigation.swift
//  Milliways
//

import SwiftUI
import Combine

enum AppSheet: Identifiable {
    case dish(MenuItem, quantity: Int)
    case account(initialPage: AccountPage? = nil)

    var id: String {
        switch self {
        case .dish(let item, let quantity): "dish-\(item.id)-\(quantity)"
        case .account(let page): "account-\(page?.rawValue ?? "home")"
        }
    }
}

enum Screen: Hashable {
    case menu
    case order
}

class AppNavigation: ObservableObject {
    @Published var path: [Screen] = []
    @Published var sheet: AppSheet?

    // false takes the app back to the welcome screen
    var isMenuActive: Bool {
        get { !path.isEmpty }
        set { path = newValue ? [.menu] : [] }
    }

    func showMenu() {
        path = [.menu]
    }

    func showOrder() {
        path = [.menu, .order]
    }

    func open(_ link: DeepLink, orderManager: OrderManager) {
        switch link {
        case .menu:
            sheet = nil
            showMenu()
        case .menuItem(let item, let quantity):
            showMenu()
            sheet = .dish(item, quantity: quantity)
        case .order(let coupon):
            sheet = nil
            if let coupon {
                orderManager.applyCoupon(coupon)
            }
            showOrder()
        case .account:
            sheet = .account()
        case .allergens:
            sheet = .account(initialPage: .allergens)
        }
    }
}
