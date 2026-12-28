//
//  OrderView.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI

struct OrderView: View {
    @ObservedObject var orderManager: OrderManager
    @Binding var popToRoot: Bool
    @Environment(\.dismiss) var dismiss
    @State private var showDelivery = false
    @State private var couponCode = ""
    @State private var showKitchenNotePrompt = false
    @State private var kitchenNoteDraft = ""

    private var kitchenNoteButtonTitle: String {
        orderManager.kitchenNote == nil ? "Add a note for the kitchen" : "Edit note for the kitchen"
    }

    var body: some View {
        VStack(spacing: 0) {
            if orderManager.items.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "cart")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)
                    Text("Your order is empty")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemGroupedBackground))

                Button(action: {
                    showDelivery = true
                }) {
                    Text("Place Order")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .padding()
                .background(Color(.systemGroupedBackground))
            } else {
                List {
                    ForEach(Array(orderManager.items.enumerated()), id: \.offset) { index, orderItem in
                        HStack {
                            if let imageName = orderItem.menuItem.imageName {
                                Image(imageName)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 50, height: 50)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(orderItem.menuItem.color)
                                    .frame(width: 50, height: 50)
                            }

                            VStack(alignment: .leading) {
                                Text(orderItem.menuItem.name)
                                    .font(.headline)
                                Text("\(orderItem.quantity) × ₭\(orderItem.menuItem.price, specifier: "%.2f")")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Text("₭\(orderItem.totalPrice, specifier: "%.2f")")
                                .font(.headline)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                orderManager.removeItem(at: index)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }

                    if let kitchenNote = orderManager.kitchenNote {
                        Text("Note: \(kitchenNote)")
                            .font(.subheadline)
                            .foregroundColor(.green)
                            .accessibilityIdentifier("kitchen-note-value")
                            .listRowBackground(Color(.systemGroupedBackground))
                    }

                    if orderManager.couponDiscount > 0 {
                        HStack {
                            Text("Coupon \(orderManager.appliedCouponCode ?? "")")
                                .font(.subheadline)
                                .foregroundColor(.green)
                            Spacer()
                            Text("-₭\(orderManager.couponDiscount, specifier: "%.2f")")
                                .font(.subheadline)
                                .foregroundColor(.green)
                        }
                        .listRowBackground(Color(.systemGroupedBackground))
                    }

                    HStack {
                        Text("Total")
                            .font(.headline)
                        Spacer()
                        Text("₭\(orderManager.finalTotal, specifier: "%.2f")")
                            .font(.headline)
                            .foregroundColor(orderManager.finalTotal < 0 ? .red : .primary)
                    }
                    .listRowBackground(Color(.systemGroupedBackground))

                    if orderManager.finalTotalInCents == 0 {
                        Text("Your order is free!")
                            .font(.headline)
                            .foregroundColor(.green)
                            .frame(maxWidth: .infinity)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color(.systemGroupedBackground))
                    }
                }
                .listStyle(.plain)

                Button(kitchenNoteButtonTitle) {
                    kitchenNoteDraft = orderManager.kitchenNote ?? ""
                    showKitchenNotePrompt = true
                }
                .accessibilityIdentifier("kitchen-note-button")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding([.horizontal, .top])
                .background(Color(.systemGroupedBackground))

                if orderManager.appliedCouponCode == nil {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            TextField("Coupon code", text: $couponCode)
                                .textFieldStyle(.roundedBorder)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.characters)
                                .accessibilityLabel("Coupon code")
                            Button("Apply") {
                                orderManager.applyCoupon(couponCode)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(orderManager.isCheckingCoupon)
                        }
                        if let error = orderManager.couponError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    .padding()
                    .background(Color(.systemGroupedBackground))
                }

                Button(action: {
                    let cents = UInt(orderManager.finalTotalInCents)
                    print("Processing payment of \(cents) cents")
                    showDelivery = true
                }) {
                    Text("Place Order")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(orderManager.isCheckingCoupon ? Color.gray : Color.green)
                        .cornerRadius(12)
                }
                .disabled(orderManager.isCheckingCoupon)
                .padding()
                .background(Color(.systemGroupedBackground))
            }
        }
        .onChange(of: orderManager.appliedCouponCode) { _, code in
            if code != nil {
                couponCode = ""
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Your Order")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .alert("Note for the kitchen", isPresented: $showKitchenNotePrompt) {
            // the system alert drops this identifier; kept so it matches Android if SwiftUI starts honouring it
            TextField("No onions, extra towel", text: $kitchenNoteDraft)
                .accessibilityIdentifier("kitchen-note-input")
            Button("Cancel", role: .cancel) {}
            Button("Save") {
                orderManager.saveKitchenNote(kitchenNoteDraft)
            }
        } message: {
            Text("The chef reads every note.")
        }
        .fullScreenCover(isPresented: $showDelivery, onDismiss: {
            orderManager.clearOrder()
        }) {
            DeliveryView(orderManager: orderManager) {
                popToRoot = false
            }
        }
    }
}
