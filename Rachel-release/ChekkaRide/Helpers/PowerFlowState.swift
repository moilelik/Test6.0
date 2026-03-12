import Foundation
import SwiftUI

enum PowerFlowState {
    case loading
    case nativeApp
    case webView(URL)
    case onboarding
}

class PowerFlowStateManager: ObservableObject {
    @Published var state: PowerFlowState = .loading
    @Published var isLoading = true
    
    private let service = CoachModExerciseService.shared
    private var attResponseTime: Date?
    private var webViewLoadTime: Date?
    
    func startFlow() {
        isLoading = true
        
        // STEP 1: Check first launch choice
        if let firstChoice = service.getFirstLaunchChoice() {
            print("📋 First launch choice: \(firstChoice)")
            
            if firstChoice == "webView" {
                // Always show WebView if first launch was WebView
                print("🌐 First launch was WebView → Always show WebView")
                loadWebViewWithFallback()
                return
            } else if firstChoice == "nativeApp" {
                // First launch was Native App → Show WebView with saved URL → fallback → empty
                print("📱 First launch was Native App → Show WebView (saved URL → fallback → empty)")
                loadWebViewForNativeAppUser()
                return
            }
        }
        
        // No first launch choice set → First launch → Proceed with ATT
        performFirstLaunchFlow()
    }
    
    private func loadWebViewWithFallback() {
        // Try saved URL first
        if let savedURL = service.getSavedURL() {
            print("🌐 Trying saved URL: \(savedURL)")
            service.coachModCheckURLStatus(url: savedURL) { [weak self] isValid in
                DispatchQueue.main.async {
                    if isValid {
                        self?.state = .webView(savedURL)
                        // Timer will stop when WebView loads (via callback)
                    } else {
                        // Try fallback
                        self?.tryFallbackOrEmptyWebView()
                    }
                    self?.isLoading = false
                }
            }
        } else {
            // No saved URL, try fallback
            tryFallbackOrEmptyWebView()
        }
    }
    
    private func loadWebViewForNativeAppUser() {
        // For users who had Native App on first launch:
        // Try saved URL → fallback → empty WebView
        if let savedURL = service.getSavedURL() {
            print("🔄 Native App user: Trying saved URL")
            service.coachModCheckURLStatus(url: savedURL) { [weak self] isValid in
                DispatchQueue.main.async {
                    if isValid {
                        print("✅ Saved URL valid → Show WebView")
                        self?.state = .webView(savedURL)
                        // Timer will stop when WebView loads (via callback)
                    } else {
                        print("❌ Saved URL invalid → Try fallback")
                        self?.tryFallbackOrEmptyWebViewForNativeApp()
                    }
                    self?.isLoading = false
                }
            }
        } else {
            print("⚠️ No saved URL → Try fallback")
            tryFallbackOrEmptyWebViewForNativeApp()
        }
    }
    
    private func tryFallbackOrEmptyWebViewForNativeApp() {
        service.coachModTryFallbackURL { [weak self] success, url in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if success, let url = url {
                    print("✅ Fallback URL loaded")
                    self.state = .webView(url)
                    // Timer will stop when WebView loads (via callback)
                } else {
                    print("⚠️ Fallback failed → Show empty WebView")
                    // Show empty WebView with base URL
                    if let baseURL = URL(string: "https://racheldsind.com/bnB7JG") {
                        self.state = .webView(baseURL)
                        // Timer will stop when WebView loads (via callback)
                    } else {
                        // Last resort: show native app
                        self.state = .nativeApp
                        self.stopTimerIfNeeded()
                    }
                }
                self.isLoading = false
            }
        }
    }
    
    private func performFirstLaunchFlow() {
        print("🚀 Starting first launch flow...")
        print("📋 Checking ATT authorization status...")
        
        // STEP 2: ATT Request (FIRST STEP ON FIRST LAUNCH)
        AppsFlyerManager.shared.start(
            attCompletion: { [weak self] in
                // Start timer when ATT response received
                self?.attResponseTime = Date()
                print("✅ ATT response received - callback called")
                print("⏱️ Timer started: ATT → WebView load")
                // ATT completed, AppsFlyer will start automatically
            },
            appsFlyerCompletion: { [weak self] ready in
                guard let self = self else {
                    print("❌ PowerFlowStateManager deallocated - cannot proceed")
                    return
                }
                
                print("📞 appsFlyerCompletion callback called with ready=\(ready)")
                
                if ready {
                    print("✅ AppsFlyer data ready - starting validations")
                } else {
                    print("⚠️ AppsFlyer timeout - proceeding with validations anyway")
                }
                
                // STEP 3: Validations (AFTER AppsFlyer)
                print("🔍 Starting validations...")
                self.performValidations()
            }
        )
    }
    
    private func performValidations() {
        print("🔍 performValidations() called")
        
        // 3.1 Date Check
        print("📅 Performing date check...")
        if !service.coachModCheckDatePublic() {
            print("❌ Date check FAILED → First launch choice: Native App")
            service.setFirstLaunchChoice("nativeApp")
            DispatchQueue.main.async {
                self.state = .nativeApp
                self.isLoading = false
            }
            return
        }
        
        // 3.2 Device Check
        if service.isIPad() {
            print("❌ iPad detected → First launch choice: Native App")
            service.setFirstLaunchChoice("nativeApp")
            DispatchQueue.main.async {
                self.state = .nativeApp
                self.isLoading = false
            }
            return
        }
        
        // 3.3 Internet Check
        print("🌐 Checking internet connection...")
        service.checkInternetConnection { [weak self] hasInternet in
            guard let self = self else { return }
            
            if !hasInternet {
                print("❌ No internet → First launch choice: Native App")
                service.setFirstLaunchChoice("nativeApp")
                DispatchQueue.main.async {
                    self.state = .nativeApp
                    self.isLoading = false
                }
                return
            }
            
            // 3.4 Server Request
            self.performServerRequest()
        }
    }
    
    private func performServerRequest() {
        print("🌐 Performing server request...")
        // Build URL with AppsFlyer parameters
        let customLink = AppsFlyerManager.shared.getCustomLink(baseURL: "https://racheldsind.com/bnB7JG")
        print("📡 Requesting URL: \(customLink)")
        
        service.coachModRequestServerURL(startURL: customLink) { [weak self] success, finalURL in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if success, let url = finalURL {
                    print("✅ Server request SUCCESS → First launch choice: WebView")
                    self.service.setFirstLaunchChoice("webView")
                    self.state = .webView(url)
                    // Timer will stop when WebView loads (via callback)
                } else {
                    print("❌ Server request FAILED → First launch choice: Native App")
                    self.service.setFirstLaunchChoice("nativeApp")
                    self.state = .nativeApp
                    // Stop timer if showing Native App
                    self.stopTimerIfNeeded()
                }
                
                self.isLoading = false
            }
        }
    }
    
    // Call this when WebView finishes loading
    func onWebViewLoaded() {
        stopTimerIfNeeded()
    }
    
    private func stopTimerIfNeeded() {
        guard let attTime = attResponseTime else { return }
        
        webViewLoadTime = Date()
        let elapsed = webViewLoadTime!.timeIntervalSince(attTime)
        
        print("⏱️ Timer stopped: WebView loaded")
        print("⏱️ Total time from ATT response to WebView load: \(String(format: "%.2f", elapsed)) seconds")
        print("   - ATT response: \(attTime)")
        print("   - WebView loaded: \(webViewLoadTime!)")
        
        // Reset for next time
        attResponseTime = nil
        webViewLoadTime = nil
    }
    
    private func tryFallbackOrEmptyWebView() {
        service.coachModTryFallbackURL { [weak self] success, url in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if success, let url = url {
                    print("✅ Fallback URL loaded")
                    self.state = .webView(url)
                    // Timer will stop when WebView loads (via callback)
                } else {
                    print("⚠️ Fallback failed → Show empty WebView")
                    // Show empty WebView with base URL
                    if let baseURL = URL(string: "https://racheldsind.com/bnB7JG") {
                        self.state = .webView(baseURL)
                        // Timer will stop when WebView loads (via callback)
                    } else {
                        // Fallback to native app only if URL creation fails
                        self.state = .nativeApp
                        self.stopTimerIfNeeded()
                    }
                }
                self.isLoading = false
            }
        }
    }
}
