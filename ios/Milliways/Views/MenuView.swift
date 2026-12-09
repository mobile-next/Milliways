//
//  MenuView.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI

struct MenuSection {
    let title: String
    let items: [MenuItem]
}

struct MenuView: View {
    @ObservedObject var orderManager: OrderManager
    @ObservedObject var navigation: AppNavigation

    var menuSections: [MenuSection] {
        [
            MenuSection(title: "MAIN DISHES", items: MenuItem.mainDishes),
            MenuSection(title: "DRINKS", items: MenuItem.drinks)
        ]
    }

    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
                        ForEach(menuSections, id: \.title) { section in
                            Section {
                                ForEach(section.items) { item in
                                    MenuItemCard(item: item)
                                        .onTapGesture {
                                            navigation.selection = MenuSelection(item: item)
                                        }
                                        .padding(.horizontal)
                                }
                            } header: {
                                HStack {
                                    Text(section.title)
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal)
                                        .padding(.vertical, 8)
                                    Spacer()
                                }
                                .background(Color(.systemBackground))
                            }
                        }

                        Text("* Shipping beyond 5 light-years distance might cost extra")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .italic()
                            .padding(.horizontal)
                            .padding(.top, 20)
                            .padding(.bottom, 40)
                    }
                    .padding(.vertical)
                }

                if orderManager.items.count > 0 {
                    Button(action: { navigation.showOrder() }) {
                        HStack {
                            Text("View Order")
                                .font(.headline)
                            Spacer()
                            Text("\(orderManager.totalQuantity) items")
                                .font(.subheadline)
                            Text("₭\(orderManager.totalPrice, specifier: "%.2f")")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(12)
                        .padding()
                    }
                }
            }

        }
        .navigationTitle("Milliways")
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.accentColor)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { navigation.showOrder() }) {
                    VStack(spacing: 0) {
                        if orderManager.totalQuantity > 0 {
                            Text("\(orderManager.totalQuantity)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 16, height: 16)
                                .background(Color.red)
                                .clipShape(Circle())
                        }
                        Image(systemName: "cart")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        .sheet(item: $navigation.selection) { selection in
            MenuItemDetailView(item: selection.item, orderManager: orderManager, quantity: selection.quantity)
        }
    }
}
