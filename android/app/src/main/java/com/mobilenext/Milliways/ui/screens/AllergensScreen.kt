package com.mobilenext.Milliways.ui.screens

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.testTagsAsResourceId
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView

private const val BUNDLED_PAGES = "file:///android_asset/"
private const val ALLERGENS_PAGE = BUNDLED_PAGES + "allergens.html"

@OptIn(ExperimentalComposeUiApi::class)
@Composable
fun AllergensScreen(onBack: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .statusBarsPadding()
            .navigationBarsPadding()
            // dialogs are their own window, so expose test tags as resource ids here too
            .semantics { testTagsAsResourceId = true }
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            modifier = Modifier.fillMaxWidth().padding(4.dp)
        ) {
            IconButton(onClick = onBack) {
                Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
            }
            Text("Allergen Guide", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
        }
        AndroidView(
            modifier = Modifier.fillMaxSize().testTag("allergens-webview"),
            factory = { context ->
                // lets chrome://inspect (and mobilewright's getByWebView) attach to it
                WebView.setWebContentsDebuggingEnabled(true)
                WebView(context).apply {
                    settings.javaScriptEnabled = true
                    settings.allowContentAccess = false
                    webViewClient = BundledPagesClient()
                    loadUrl(ALLERGENS_PAGE)
                }
            }
        )
    }
}

// Keeps the web view on the pages that ship inside the app: a web link on a page
// opens in the browser, and anything else is refused.
private class BundledPagesClient : WebViewClient() {
    override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
        val url = request.url
        if (url.toString().startsWith(BUNDLED_PAGES)) {
            return false
        }
        if (url.scheme == "https") {
            openInBrowser(view, url)
        }
        return true
    }

    private fun openInBrowser(view: WebView, url: Uri) {
        try {
            view.context.startActivity(Intent(Intent.ACTION_VIEW, url))
        } catch (e: ActivityNotFoundException) {
            // no browser on this device: stay on the page
        }
    }
}
