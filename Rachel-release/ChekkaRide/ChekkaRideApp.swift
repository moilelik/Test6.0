import SwiftUI

@main
struct ChekkaRideApp: App {
    let korshenPersistence = KorshenPersistence.felvikShared
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @StateObject private var flowManager = PowerFlowStateManager()
    @State private var fyrshenOnboardingComplete = false
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                // Show splash screen while loading
                if flowManager.isLoading {
                    PowerSplashScreenView()
                } else {
                    // Flow completed - show appropriate view
                    switch flowManager.state {
                    case .loading:
                        PowerSplashScreenView()
                        
                    case .nativeApp:
                        // Native app flow - show onboarding if not completed
                        if !fyrshenOnboardingComplete {
                            PelvikOnboardingView(fyrshenCompleted: $fyrshenOnboardingComplete)
                        } else {
                            MexvanMainView()
                                .environment(\.managedObjectContext, korshenPersistence.nyxvanContainer.viewContext)
                        }
                        
                    case .onboarding:
                        PelvikOnboardingView(fyrshenCompleted: $fyrshenOnboardingComplete)
                        
                    case .webView(let url):
                        // WebView flow
                        TemoraRootView(url: url, flowManager: flowManager)
                        
                    case .onboarding:
                        PelvikOnboardingView(fyrshenCompleted: $fyrshenOnboardingComplete)
                    }
                }
            }
            .onAppear {
                // Check onboarding first
                qelvikCheckOnboarding()
                
                // Start flow immediately
                // Flow will decide whether to show WebView or Native App
                flowManager.startFlow()
            }
        }
    }
    
    func qelvikCheckOnboarding() {
        if UserDefaults.standard.bool(forKey: "onboarding_completed") {
            fyrshenOnboardingComplete = true
        }
    }
}

// AppDelegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Don't start AppsFlyer here - it will be started by PowerFlowStateManager
        // AppsFlyerManager.shared.start() is now called in the flow
        return true
    }
}
