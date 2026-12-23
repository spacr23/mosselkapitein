import SwiftUI
import WebKit

/// The whole game runs in a WKWebView. The web files ship inside the app and are
/// served from `mossel://localhost/` by `WebAssetHandler`, which gives the page a
/// stable origin: localStorage (the saved voyage) survives app restarts and updates.
struct GameView: UIViewRepresentable {
    static let startURL = URL(string: "\(WebAssetHandler.scheme)://localhost/index.html")!

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(WebAssetHandler(), forURLScheme: WebAssetHandler.scheme)
        config.websiteDataStore = .default()                 // persistent: keeps the save game
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.isElementFullscreenEnabled = true

        // Lets game.js know it runs inside the app (no service worker, no install hint).
        let flag = WKUserScript(source: "window.MK_NATIVE = true;",
                                injectionTime: .atDocumentStart, forMainFrameOnly: true)
        config.userContentController.addUserScript(flag)

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 4/255, green: 17/255, blue: 29/255, alpha: 1)
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.pinchGestureRecognizer?.isEnabled = false
        web.allowsBackForwardNavigationGestures = false
        web.allowsLinkPreview = false
        web.navigationDelegate = context.coordinator
        #if DEBUG
        web.isInspectable = true                             // Safari > Ontwikkel > Simulator/iPhone
        #endif
        web.load(URLRequest(url: Self.startURL))
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        // If iOS kills the web content process (memory pressure on older phones),
        // reload instead of leaving a white screen. The game autosaves every few seconds.
        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            webView.load(URLRequest(url: GameView.startURL))
        }

        // Links to the outside world (GitHub, diag page on the web) open in Safari.
        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else { return decisionHandler(.cancel) }
            if url.scheme == WebAssetHandler.scheme || action.targetFrame?.isMainFrame == false {
                return decisionHandler(.allow)
            }
            if action.navigationType == .linkActivated, ["http", "https"].contains(url.scheme ?? "") {
                UIApplication.shared.open(url)
                return decisionHandler(.cancel)
            }
            decisionHandler(.allow)
        }
    }
}
