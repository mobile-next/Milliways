package com.mobilenext.Milliways.ui.screens

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.mobilenext.Milliways.model.MenuItem

enum class AccountPage { ACCOUNT, EDIT_PROFILE, RESTAURANTS, README, ALLERGENS }

// A dish opened in the detail dialog, and the quantity the dialog starts with
data class MenuSelection(val item: MenuItem, val quantity: Int = 1)

// Which dialog is open on top of the current screen.
// Screens read and change it, and so does a deep link.
class AppNavigation {
    var accountPage: AccountPage? by mutableStateOf(null)
    var selection: MenuSelection? by mutableStateOf(null)

    fun closeDialogs() {
        accountPage = null
        selection = null
    }
}
