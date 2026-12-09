//
//  AllergensView.swift
//  Milliways
//

import SwiftUI
import WebKit

struct AllergensView: View {
    var body: some View {
        BundledWebView(page: "allergens")
            .navigationTitle("Allergen Guide")
            .navigationBarTitleDisplayMode(.inline)
    }
}

// Shows an HTML page that ships inside the app. It only ever loads bundled files:
// a web link on the page opens in the browser, and anything else is refused.
struct BundledWebView: UIViewRepresentable {
    let page: String

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        // lets Safari Web Inspector (and mobilewright's getByWebView) attach to it
        webView.isInspectable = true
        webView.accessibilityIdentifier = "\(page)-webview"
        webView.navigationDelegate = context.coordinator
        if let url = Bundle.main.url(forResource: page, withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.cancel)
                return
            }
            if isBundledPage(url) {
                decisionHandler(.allow)
                return
            }
            if url.scheme == "https" {
                UIApplication.shared.open(url)
            }
            decisionHandler(.cancel)
        }

        private func isBundledPage(_ url: URL) -> Bool {
            let bundlePath = Bundle.main.bundleURL.standardizedFileURL.path + "/"
            return url.isFileURL && url.standardizedFileURL.path.hasPrefix(bundlePath)
        }
    }
}
