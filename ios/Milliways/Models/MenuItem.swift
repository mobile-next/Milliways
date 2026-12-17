//
//  MenuItem.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI

struct MenuItem: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let price: Double
    let color: Color
    var imageName: String? = nil

    // ponytail: menu content is stored as its own English key, so the string
    // catalog is the single place translations live — no parallel content model.
    var localizedName: String { localized(name) }
    var localizedDescription: String { localized(description) }
}

/// Looks a runtime string up in the string catalog, falling back to itself.
func localized(_ key: String) -> String {
    String(localized: String.LocalizationValue(key))
}

extension MenuItem {
    // the name as it appears in a link: "Soup of the Day" is milliways://menu/soup-of-the-day
    var slug: String {
        name.lowercased().replacingOccurrences(of: " ", with: "-")
    }

    static let mainDishes: [MenuItem] = [
        MenuItem(name: "Ameglian Major Cow", description: "The finest cut from a cow that wants to be eaten", price: 35.00, color: .brown, imageName: "Steak"),
        MenuItem(name: "Green Salad", description: "Fresh greens from the hydroponic gardens of Alpha Centauri", price: 22.00, color: .green, imageName: "GreenSalad"),
        MenuItem(name: "Soup of the Day", description: "Today's special soup, ingredients vary by solar system", price: 28.00, color: .orange, imageName: "Soup"),
        MenuItem(name: "Quantum Shrimp Cascade", description: "A bowl of shrimp that exist in multiple flavor states until you take the first bite", price: 38.00, color: .pink, imageName: "Shrimp"),
        MenuItem(name: "Krikkit Fried Logic", description: "An impossible dish that paradoxically tastes like everything you've ever eaten and nothing at all", price: 40.00, color: .cyan, imageName: "FriedLogic")
    ]

    static let drinks: [MenuItem] = [
        MenuItem(name: "Pan Galactic Gargle Blaster", description: "Like having your brains smashed out by a slice of lemon wrapped around a large gold brick", price: 5.50, color: .yellow, imageName: "PanGalacticGargleBlaster"),
        MenuItem(name: "Water", description: "Pure H2O from Earth's finest springs", price: 3.00, color: .blue, imageName: "Water"),
        MenuItem(name: "Coffee", description: "Hot caffeinated beverage to keep you awake through the apocalypse", price: 4.50, color: .brown, imageName: "Coffee"),
        MenuItem(name: "Infinite Improbability Float", description: "Odds of getting the same flavor twice are approximately 1 in 10⁸⁰⁰⁰⁰⁰", price: 6.00, color: .purple, imageName: "InfiniteImprobabilityFloat"),
        MenuItem(name: "Dark Matter Martini", description: "So dense it distorts the glass around it; one sip and your hangover develops before you finish drinking", price: 5.75, color: .black, imageName: "DarkMatterMartini")
    ]

    static let all = mainDishes + drinks
}
