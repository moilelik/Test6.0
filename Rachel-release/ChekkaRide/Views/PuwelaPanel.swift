import SwiftUI
import WebKit
import StoreKit

struct PuwelaPanel: UIViewRepresentable {
    let url: URL
    let onError: (() -> Void)?
    let onWebViewLoaded: (() -> Void)?
    
    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_6_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.6 Mobile/15E148 Safari/604.1"
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.navigationDelegate = context.coordinator
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url != url {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onError: onError, onWebViewLoaded: onWebViewLoaded)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        let onError: (() -> Void)?
        let onWebViewLoaded: (() -> Void)?
        
        init(onError: (() -> Void)?, onWebViewLoaded: (() -> Void)?) {
            self.onError = onError
            self.onWebViewLoaded = onWebViewLoaded
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            print("❌ WebView navigation error: \(error.localizedDescription)")
            
            if isNetworkError(error) {
                onError?()
            }
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("❌ WebView provisional navigation error: \(error.localizedDescription)")
            
            if isNetworkError(error) {
                onError?()
            }
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            // Check for 404 errors via JavaScript
            checkFor404(in: webView)
            
            // Notify that WebView has loaded
            onWebViewLoaded?()
        }
        
        private func checkFor404(in webView: WKWebView) {
            let script = """
            (function() {
                var title = document.title.toLowerCase();
                var bodyText = document.body.innerText.toLowerCase();
                var is404 = title.includes('404') || 
                           bodyText.includes('404') || 
                           bodyText.includes('not found');
                return is404;
            })();
            """
            
            webView.evaluateJavaScript(script) { [weak self] result, error in
                if let is404 = result as? Bool, is404 {
                    print("❌ 404 error detected")
                    self?.onError?()
                }
            }
        }
        
        private func isNetworkError(_ error: Error) -> Bool {
            let nsError = error as NSError
            return nsError.domain == NSURLErrorDomain && (
                nsError.code == NSURLErrorTimedOut ||
                nsError.code == NSURLErrorNotConnectedToInternet ||
                nsError.code == NSURLErrorNetworkConnectionLost
            )
        }
    }
}

struct TemoraRootView: View {
    let url: URL
    @State private var currentURL: URL
    @ObservedObject var flowManager: PowerFlowStateManager
    @State private var hasShownRating = false
    
    init(url: URL, flowManager: PowerFlowStateManager) {
        self.url = url
        self._currentURL = State(initialValue: url)
        self.flowManager = flowManager
    }
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            PuwelaPanel(
                url: currentURL,
                onError: {
                    // Error handler - try fallback
                    handleWebViewError()
                },
                onWebViewLoaded: {
                    // Notify flow manager that WebView loaded (for timing)
                    flowManager.onWebViewLoaded()
                    
                    // Show rating dialog directly when WebView loads
                    requestAppRating()
                }
            )
        }
    }
    
    private func requestAppRating() {
        // Only show once per app launch
        guard !hasShownRating else { return }
        
        // Small delay to ensure WebView is fully loaded
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            hasShownRating = true
            
            // Request app rating using StoreKit - shows system rating dialog directly
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                SKStoreReviewController.requestReview(in: windowScene)
                print("⭐ App rating dialog requested")
            } else {
                // Fallback: open App Store page
                if let appStoreURL = URL(string: "https://apps.apple.com/app/id6758731974") {
                    UIApplication.shared.open(appStoreURL)
                    print("⭐ Opening App Store page")
                }
            }
        }
    }
    
    private func handleWebViewError() {
        CoachModExerciseService.shared.coachModTryFallbackURL { success, fallbackURL in
            DispatchQueue.main.async {
                if success, let fallbackURL = fallbackURL {
                    // Reload with fallback URL
                    currentURL = fallbackURL
                    print("✅ Fallback URL loaded")
                } else {
                    // Show native app
                    UserDefaults.standard.set(true, forKey: CoachModExerciseService.StorageKeys.enforceNative)
                    flowManager.state = .nativeApp
                }
            }
        }
    }
}
