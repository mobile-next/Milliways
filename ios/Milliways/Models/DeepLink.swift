//
//  DeepLink.swift
//  Milliways
//

import Foundation

// A parsed milliways:// link. Links come from outside the app, so a link is only
// ever turned into one of these known routes; nothing from it is used as a URL or a path.
enum DeepLink {
    case menu
    case menuItem(MenuItem, quantity: Int)
    case order(coupon: String?)
    case account
    case allergens

    static let scheme = "milliways"
    static let maxQuantity = 99
    static let maxCouponLength = 20

    init?(url: URL) {
        guard url.scheme?.lowercased() == Self.scheme,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let host = components.host?.lowercased() else {
            return nil
        }
        let path = components.path.split(separator: "/").map(String.init)
        let query = components.queryItems ?? []

        switch (host, path.count) {
        case ("menu", 0):
            self = .menu
        case ("menu", 1):
            // an unknown dish still lands on the menu, like a product page that no longer exists
            guard let item = MenuItem.all.first(where: { $0.slug == path[0].lowercased() }) else {
                self = .menu
                return
            }
            self = .menuItem(item, quantity: Self.quantity(from: query))
        case ("order", 0):
            self = .order(coupon: Self.coupon(from: query))
        case ("account", 0):
            self = .account
        case ("allergens", 0):
            self = .allergens
        default:
            return nil
        }
    }

    private static func value(of name: String, in query: [URLQueryItem]) -> String? {
        query.first(where: { $0.name == name })?.value
    }

    private static func quantity(from query: [URLQueryItem]) -> Int {
        guard let text = value(of: "quantity", in: query),
              let quantity = Int(text),
              (1...maxQuantity).contains(quantity) else {
            return 1
        }
        return quantity
    }

    private static func coupon(from query: [URLQueryItem]) -> String? {
        guard let code = value(of: "coupon", in: query),
              !code.isEmpty,
              code.count <= maxCouponLength,
              code.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else {
            return nil
        }
        return code
    }
}
