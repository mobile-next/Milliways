//
//  AccountView.swift
//  Milliways
//

import SwiftUI

struct PastOrder: Identifiable {
    let id = UUID()
    let date: String
    let total: Double
}

enum AccountPage: String {
    case editProfile
    case restaurants
    case readme
    case allergens
}

struct AccountView: View {
    static let websiteURL = URL(string: "https://mobilenext.ai")!

    @State private var path: [AccountPage]
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @AppStorage("profile.name") private var savedName = "Glorpax"

    let pastOrders = [
        PastOrder(date: "Feb 17, 2065", total: 78.50),
        PastOrder(date: "Jun 3, 2065", total: 45.75),
        PastOrder(date: "Oct 12, 2065", total: 112.00)
    ]

    init(initialPage: AccountPage? = nil) {
        _path = State(initialValue: initialPage.map { [$0] } ?? [])
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                // Profile header
                Section {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Hi \(savedName)!")
                                .font(.system(size: 26, weight: .bold))
                            Text("Pro Cosmic Foodie 🌌")
                                .font(.subheadline)
                                .foregroundColor(.orange)
                        }

                        Spacer()

                        Image("Avatar")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.orange, lineWidth: 2))
                    }
                    .padding(.vertical, 8)

                    NavigationLink("Edit Profile", value: AccountPage.editProfile)
                    NavigationLink("Find a Restaurant", value: AccountPage.restaurants)
                    .accessibilityIdentifier("find-restaurant")
                    NavigationLink("README", value: AccountPage.readme)
                    NavigationLink("Allergen Guide", value: AccountPage.allergens)
                    .accessibilityIdentifier("allergen-guide")
                    Button(action: { openURL(Self.websiteURL) }) {
                        HStack {
                            Text("Visit our website")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    .accessibilityIdentifier("visit-website")
                }

                // Stats
                Section {
                    HStack {
                        VStack {
                            Text("3")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Orders")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)

                        Divider()

                        VStack {
                            Text("₭431.93")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Total Spent")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)

                        Divider()

                        VStack {
                            Text("19")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("Light-years")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 8)
                }

                // Past orders
                Section(header: Text("Past Orders")) {
                    ForEach(pastOrders) { order in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(LocalizedStringKey(order.date))
                                    .font(.headline)
                                Text("Delivered across the galaxy")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Text("₭\(order.total, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundColor(.orange)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationDestination(for: AccountPage.self) { page in
                switch page {
                case .editProfile: EditProfileView()
                case .restaurants: RestaurantsView()
                case .readme: ReadmeView()
                case .allergens: AllergensView()
                }
            }
            .navigationTitle("My Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}
