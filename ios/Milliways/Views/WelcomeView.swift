//
//  WelcomeView.swift
//  Milliways
//
//  Created by gilm on 05/11/2025.
//

import SwiftUI

struct WelcomeView: View {
    @ObservedObject var orderManager: OrderManager
    @State private var floatOffset: CGFloat = 0
    @StateObject private var navigation = AppNavigation()

    var body: some View {
        NavigationStack(path: $navigation.path) {
            ZStack {
                // Background image
                Image("HeroBackground")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()

                VStack {
                    Text("Welcome to Milliways")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    // Floating foreground image
                    Image("HeroForeground")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .padding(.horizontal, 40)
                        .offset(y: floatOffset - 40)
                        .onAppear {
                            withAnimation(
                                .easeInOut(duration: 2.0)
                                .repeatForever(autoreverses: true)
                            ) {
                                floatOffset = 20
                            }
                        }

                    Spacer()

                    Button(action: { navigation.showMenu() }) {
                        Text("New Order")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, 60)
                    .padding(.bottom)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Screen.self) { screen in
                switch screen {
                case .menu:
                    MenuView(orderManager: orderManager, navigation: navigation)
                case .order:
                    OrderView(orderManager: orderManager, popToRoot: $navigation.isMenuActive)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        navigation.sheet = .account()
                    }) {
                        Image(systemName: "person.circle")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .sheet(item: $navigation.sheet) { sheet in
            switch sheet {
            case .dish(let item, let quantity):
                MenuItemDetailView(item: item, orderManager: orderManager, quantity: quantity)
            case .account(let initialPage):
                AccountView(initialPage: initialPage)
            }
        }
        .onOpenURL { url in
            if let link = DeepLink(url: url) {
                navigation.open(link, orderManager: orderManager)
            }
        }
    }
}
