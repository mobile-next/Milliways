//
//  AppNavigation.swift
//  Milliways
//

import SwiftUI
import Combine

// A dish opened in the detail sheet, and the quantity the sheet starts with
struct MenuSelection: Identifiable {
    let id = UUID()
    let item: MenuItem
    var quantity = 1
}

// A screen pushed on top of the welcome screen
enum Screen: Hashable {
    case menu
    case order
}

// Where the app is: which screens are pushed and which sheet is open.
// Views bind to it, and a deep link changes it.
class AppNavigation: ObservableObject {
    @Published var path: [Screen] = [] {
        didSet {
            // leaving the menu also closes the dish that was opened from it
            if path.isEmpty {
                selection = nil
            }
        }
    }
    @Published var selection: MenuSelection?
    @Published var showAccount = false {
        didSet {
            if !showAccount {
                showAllergens = false
            }
        }
    }
    @Published var showAllergens = false

    // false takes the app back to the welcome screen
    var isMenuActive: Bool {
        get { !path.isEmpty }
        set { path = newValue ? [.menu] : [] }
    }

    // UIKit refuses to present a sheet while another transition is running
    private static let transitionDelay: TimeInterval = 0.6

    func showMenu() {
        path = [.menu]
    }

    func showOrder() {
        path = [.menu, .order]
    }

    func open(_ link: DeepLink, orderManager: OrderManager) {
        let sheetWasOpen = selection != nil || showAccount
        selection = nil
        showAccount = false

        switch link {
        case .menu:
            showMenu()
        case .menuItem(let item, let quantity):
            let stackChanges = path != [.menu]
            showMenu()
            afterTransition(if: sheetWasOpen || stackChanges) {
                self.selection = MenuSelection(item: item, quantity: quantity)
            }
        case .order(let coupon):
            if let coupon {
                orderManager.applyCoupon(coupon)
            }
            showOrder()
        case .account:
            afterTransition(if: sheetWasOpen) {
                self.showAccount = true
            }
        case .allergens:
            afterTransition(if: sheetWasOpen) {
                self.showAccount = true
                self.showAllergens = true
            }
        }
    }

    private func afterTransition(if needsToWait: Bool, _ action: @escaping () -> Void) {
        if needsToWait {
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.transitionDelay, execute: action)
        } else {
            action()
        }
    }
}
