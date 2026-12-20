//
//  MenuItemDetailView.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI

struct MenuItemDetailView: View {
    let item: MenuItem
    @ObservedObject var orderManager: OrderManager
    @Environment(\.dismiss) var dismiss
    @State private var quantity: Int
    @State private var showAgeCheck = false

    init(item: MenuItem, orderManager: OrderManager, quantity: Int = 1) {
        self.item = item
        self.orderManager = orderManager
        _quantity = State(initialValue: quantity)
    }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    if let imageName = item.imageName {
                        Image(imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(height: geometry.size.height * 0.5)
                    } else {
                        RoundedRectangle(cornerRadius: 0)
                            .fill(item.color)
                            .frame(height: geometry.size.height * 0.5)
                    }

                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                            .padding()
                    }
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text(item.localizedName)
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("₭\(item.price, specifier: "%.2f")")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)

                        Text(item.localizedDescription)
                            .font(.body)
                            .foregroundColor(.secondary)

                        Spacer(minLength: 100)
                    }
                    .padding()
                }

                VStack {
                    HStack(spacing: 12) {
                        // Quantity counter
                        HStack(spacing: 0) {
                            Button(action: {
                                if quantity > 1 { quantity -= 1 }
                            }) {
                                Text("−")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .frame(width: 44, height: 44)
                                    .foregroundColor(quantity > 1 ? .primary : .gray)
                            }
                            .accessibilityIdentifier("quantity-decrease")

                            Text("\(quantity)")
                                .font(.headline)
                                .frame(width: 36)
                                .accessibilityIdentifier("quantity-value")

                            Button(action: {
                                quantity += 1
                            }) {
                                Text("+")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .frame(width: 44, height: 44)
                            }
                            .accessibilityIdentifier("quantity-increase")
                        }
                        .background(Color(.systemGray6))
                        .cornerRadius(10)

                        // Add to Order button
                        Button(action: {
                            if item.name == "Dark Matter Martini" {
                                showAgeCheck = true
                                return
                            }
                            addToOrder()
                        }) {
                            Text("Add to Order")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .background(Color(.systemBackground))
            }
            .ignoresSafeArea(edges: .top)
        }
        .alert("You must be 18 or older to order a Dark Matter Martini", isPresented: $showAgeCheck) {
            Button("I'm 18 or older") { addToOrder() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func addToOrder() {
        orderManager.addItem(item, quantity: quantity)
        dismiss()
    }
}
