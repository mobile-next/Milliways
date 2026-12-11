package com.mobilenext.Milliways

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.EnterTransition
import androidx.compose.animation.ExitTransition
import androidx.compose.animation.core.tween
import androidx.compose.animation.slideInHorizontally
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutHorizontally
import androidx.compose.animation.slideOutVertically
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.mobilenext.Milliways.model.DeepLink
import com.mobilenext.Milliways.model.OrderManager
import com.mobilenext.Milliways.ui.screens.AccountDialog
import com.mobilenext.Milliways.ui.screens.AccountPage
import com.mobilenext.Milliways.ui.screens.AppNavigation
import com.mobilenext.Milliways.ui.screens.DeliveryScreen
import com.mobilenext.Milliways.ui.screens.MenuScreen
import com.mobilenext.Milliways.ui.screens.MenuSelection
import com.mobilenext.Milliways.ui.screens.OrderScreen
import com.mobilenext.Milliways.ui.screens.WelcomeScreen
import com.mobilenext.Milliways.ui.screens.allMenuItems
import com.mobilenext.Milliways.ui.theme.MilliwaysTheme

private const val ROUTE_WELCOME = "welcome"
private const val ROUTE_MENU = "menu"
private const val ROUTE_ORDER = "order"
private const val ROUTE_DELIVERY = "delivery"

private const val TRANSITION_MS = 350

class MainActivity : ComponentActivity() {
    // the milliways:// link the app was opened with, until the app has gone where it points
    private var pendingLink: DeepLink? by mutableStateOf(null)

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        pendingLink = DeepLink.parse(intent.dataString)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        // a recreated activity (rotation) has already followed its link
        if (savedInstanceState == null) {
            pendingLink = DeepLink.parse(intent.dataString)
        }
        setContent {
            MilliwaysTheme {
                val navController = rememberNavController()
                val orderManager = remember { OrderManager() }
                val navigation = remember { AppNavigation() }

                NavHost(
                    navController = navController,
                    startDestination = ROUTE_WELCOME,
                    // iOS-style push: new screen slides in from the right, current
                    // screen slides out partway to the left (and reverses on pop).
                    enterTransition = {
                        slideInHorizontally(tween(TRANSITION_MS)) { it }
                    },
                    exitTransition = {
                        slideOutHorizontally(tween(TRANSITION_MS)) { -it / 3 }
                    },
                    popEnterTransition = {
                        slideInHorizontally(tween(TRANSITION_MS)) { -it / 3 }
                    },
                    popExitTransition = {
                        slideOutHorizontally(tween(TRANSITION_MS)) { it }
                    }
                ) {
                    composable(
                        ROUTE_WELCOME,
                        // Closing Delivery pops straight back to Welcome (skipping Menu/Order) —
                        // let the cover's own slide-down read as the transition, Welcome just stays put.
                        popEnterTransition = {
                            if (initialState.destination.route == ROUTE_DELIVERY) {
                                EnterTransition.None
                            } else {
                                slideInHorizontally(tween(TRANSITION_MS)) { -it / 3 }
                            }
                        }
                    ) {
                        WelcomeScreen(
                            orderManager = orderManager,
                            onOpenAccount = { navigation.accountPage = AccountPage.ACCOUNT },
                            onNewOrder = { navController.navigate(ROUTE_MENU) }
                        )
                    }
                    composable(ROUTE_MENU) {
                        MenuScreen(
                            orderManager = orderManager,
                            navigation = navigation,
                            onBack = { navController.popBackStack() },
                            onViewOrder = { navController.navigate(ROUTE_ORDER) }
                        )
                    }
                    composable(
                        ROUTE_ORDER,
                        // Order stays static underneath while Delivery slides up as a cover.
                        exitTransition = { ExitTransition.None }
                    ) {
                        OrderScreen(
                            orderManager = orderManager,
                            onBack = { navController.popBackStack() },
                            onPlaceOrder = { navController.navigate(ROUTE_DELIVERY) }
                        )
                    }
                    composable(
                        ROUTE_DELIVERY,
                        // iOS fullScreenCover: slides up from the bottom over the
                        // current screen, and slides back down on close.
                        enterTransition = {
                            slideInVertically(tween(TRANSITION_MS)) { it }
                        },
                        exitTransition = { ExitTransition.None },
                        popExitTransition = {
                            slideOutVertically(tween(TRANSITION_MS)) { it }
                        }
                    ) {
                        DeliveryScreen(
                            orderManager = orderManager,
                            onClose = {
                                orderManager.clearOrder()
                                navController.popBackStack(ROUTE_WELCOME, inclusive = false)
                            }
                        )
                    }
                }

                navigation.accountPage?.let { page ->
                    AccountDialog(
                        page = page,
                        onNavigate = { navigation.accountPage = it },
                        onDismiss = { navigation.accountPage = null }
                    )
                }

                LaunchedEffect(pendingLink) {
                    pendingLink?.let { link ->
                        pendingLink = null
                        open(link, navController, navigation, orderManager)
                    }
                }
            }
        }
    }

    private fun open(link: DeepLink, navController: NavHostController, navigation: AppNavigation, orderManager: OrderManager) {
        navigation.closeDialogs()
        when (link) {
            DeepLink.Menu -> navController.showMenu(orderManager)
            is DeepLink.MenuItem -> {
                navController.showMenu(orderManager)
                // a dish that is not on the menu still lands on the menu
                val item = allMenuItems.find { it.slug == link.slug }
                if (item != null) {
                    navigation.selection = MenuSelection(item, link.quantity)
                }
            }
            is DeepLink.Order -> {
                navController.showMenu(orderManager)
                if (link.coupon != null) {
                    orderManager.applyCoupon(link.coupon)
                }
                navController.navigate(ROUTE_ORDER)
            }
            DeepLink.Account -> navigation.accountPage = AccountPage.ACCOUNT
            DeepLink.Allergens -> navigation.accountPage = AccountPage.ALLERGENS
        }
    }

    // Leaves the menu on top, with Welcome under it
    private fun NavHostController.showMenu(orderManager: OrderManager) {
        if (currentDestination?.route == ROUTE_MENU) return

        // leaving the delivery screen ends that order, as its Close button does
        if (currentDestination?.route == ROUTE_DELIVERY) {
            orderManager.clearOrder()
        }
        if (!popBackStack(ROUTE_MENU, inclusive = false)) {
            navigate(ROUTE_MENU)
        }
    }
}
