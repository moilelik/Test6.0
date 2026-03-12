
import Foundation
import AppsFlyerLib
import AppTrackingTransparency
import AdSupport
import UIKit

class AppsFlyerManager: NSObject, AppsFlyerLibDelegate {
    
    static let shared = AppsFlyerManager()
    
    private var isInitialized = false
    private var attStatusReceived = false
    private var attCompletion: (() -> Void)?
    private var appsFlyerCompletion: ((Bool) -> Void)?
    private var dataReadyTimer: Timer?
    private var conversionData: [AnyHashable: Any] = [:]
    
    private override init() {
        super.init()
        setupAppsFlyer()
    }
    
    // Настройка AppsFlyer
    private func setupAppsFlyer() {
        let appsFlyer = AppsFlyerLib.shared()
        appsFlyer.appsFlyerDevKey = "sLLXFbNHntnpcH7kuSQxJH"
        appsFlyer.appleAppID = "6758731974"
        appsFlyer.waitForATTUserAuthorization(timeoutInterval: 60)
        appsFlyer.delegate = self
    }
    
    // Запрос разрешения и старт с callbacks
    func start(attCompletion: (() -> Void)? = nil, appsFlyerCompletion: ((Bool) -> Void)? = nil) {
        self.attCompletion = attCompletion
        self.appsFlyerCompletion = appsFlyerCompletion
        
        // Ensure ATT request is called on main thread with a small delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            
            if #available(iOS 14, *) {
                // Check current ATT status
                let currentStatus = ATTrackingManager.trackingAuthorizationStatus
                print("📊 Current ATT Status: \(currentStatus.rawValue)")
                
                if currentStatus == .notDetermined {
                    print("🔔 Requesting ATT authorization (first time)...")
                    ATTrackingManager.requestTrackingAuthorization { [weak self] status in
                        print("✅ ATT Response Status: \(status.rawValue)")
                        self?.attStatusReceived = true
                        self?.attCompletion?()
                        self?.attCompletion = nil
                        
                        // Start AppsFlyer after ATT response
                        print("🚀 Starting AppsFlyer...")
                        AppsFlyerLib.shared().start()
                        
                        // Wait for AppsFlyer data
                        self?.waitForDataReady()
                    }
                } else {
                    // ATT already determined (user already answered)
                    print("ℹ️ ATT already determined: \(currentStatus.rawValue)")
                    self.attStatusReceived = true
                    self.attCompletion?()
                    self.attCompletion = nil
                    
                    // Start AppsFlyer immediately
                    print("🚀 Starting AppsFlyer (ATT already determined)...")
                    AppsFlyerLib.shared().start()
                    self.waitForDataReady()
                }
            } else {
                // iOS < 14: No ATT needed
                print("⚠️ iOS < 14: ATT not available")
                self.attStatusReceived = true
                attCompletion?()
                self.attCompletion = nil
                AppsFlyerLib.shared().start()
                self.waitForDataReady()
            }
        }
    }
    
    // Wait for AppsFlyer UID (sub1) and IDFA (sub2) to be ready
    private func waitForDataReady() {
        print("⏳ Waiting for AppsFlyer data...")
        let startTime = Date()
        let timeout: TimeInterval = 5.0
        
        // Invalidate any existing timer
        dataReadyTimer?.invalidate()
        
        // Create timer on main run loop (check more frequently)
        dataReadyTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            let appsFlyerUID = AppsFlyerLib.shared().getAppsFlyerUID() ?? ""
            let advertisingID = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            
            let elapsed = Date().timeIntervalSince(startTime)
            
            // Log progress every 2 seconds
            if Int(elapsed * 2) % 4 == 0 {
                print("⏳ Checking AppsFlyer data... initialized=\(self.isInitialized), UID=\(appsFlyerUID.isEmpty ? "empty" : "ready"), IDFA=\(advertisingID == "00000000-0000-0000-0000-000000000000" ? "zero" : "ready"), elapsed=\(String(format: "%.1f", elapsed))s")
            }
            
            // Check if ready: 
            // - AppsFlyer initialized (conversion data received)
            // - AND (UID is ready OR we've waited long enough)
            // We proceed even if IDFA is zero, as user might have denied tracking (ATT status 3)
            let hasUID = !appsFlyerUID.isEmpty
            let hasValidIDFA = advertisingID != "00000000-0000-0000-0000-000000000000"
            
            // Ready if initialized and we have UID (IDFA can be zero if user denied tracking)
            let isReady = self.isInitialized && hasUID
            
            // Also proceed after timeout even if not fully ready
            let shouldProceed = elapsed >= timeout
            
            if isReady || shouldProceed {
                timer.invalidate()
                self.dataReadyTimer = nil
                
                print("📊 Final check - initialized=\(self.isInitialized), UID=\(hasUID ? appsFlyerUID.prefix(10) + "..." : "empty"), IDFA=\(hasValidIDFA ? String(advertisingID.prefix(10)) + "..." : "zero/denied")")
                
                if isReady {
                    print("✅ AppsFlyer data ready - proceeding with validations")
                } else if shouldProceed {
                    print("⚠️ AppsFlyer timeout after \(String(format: "%.1f", elapsed))s - proceeding anyway")
                    print("   Note: IDFA may be zero if user denied tracking (ATT status 3)")
                }
                
                // Call completion on main thread
                // We consider it ready if we have UID, even if IDFA is zero
                let finalReady = self.isInitialized && hasUID
                DispatchQueue.main.async {
                    self.appsFlyerCompletion?(finalReady)
                    self.appsFlyerCompletion = nil
                }
            }
        }
        
        // Add timer to main run loop
        if let timer = dataReadyTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
    
    // Callback с данными атрибуции
    func onConversionDataSuccess(_ conversionInfo: [AnyHashable : Any]) {
        // Save conversion data
        conversionData = conversionInfo
        
        print("LOG : \(conversionInfo)")
        print("✅ AppsFlyer conversion data received - marking as initialized")
        
        // Print all conversion data parameters
        print("📋 Conversion Data Parameters:")
        for (key, value) in conversionInfo {
            if let keyString = key as? String {
                print("   \(keyString): \(value)")
            } else {
                print("   \(key): \(value)")
            }
        }
        
        isInitialized = true
        
        // Immediately check if we're ready (in case timer hasn't checked yet)
        checkIfReadyNow()
    }
    
    // Check if data is ready right now
    private func checkIfReadyNow() {
        let appsFlyerUID = AppsFlyerLib.shared().getAppsFlyerUID() ?? ""
        let advertisingID = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        
        let hasUID = !appsFlyerUID.isEmpty
        let hasValidIDFA = advertisingID != "00000000-0000-0000-0000-000000000000"
        
        if isInitialized && hasUID {
            print("✅ Data ready check: UID=\(hasUID), IDFA=\(hasValidIDFA ? "valid" : "zero")")
            // If we have UID, we can proceed (IDFA can be zero if user denied tracking)
            if let completion = appsFlyerCompletion {
                dataReadyTimer?.invalidate()
                dataReadyTimer = nil
                print("✅ Calling completion immediately - data is ready")
                DispatchQueue.main.async {
                    completion(true)
                    self.appsFlyerCompletion = nil
                }
            }
        }
    }
    
    func onConversionDataFail(_ error: Error) {
        print("❌ AppsFlyer conversion data error: \(error.localizedDescription)")
        print("⚠️ Marking as initialized anyway to proceed")
        isInitialized = true // Mark as initialized even on error
    }
    
    // Get AppsFlyer UID (sub1)
    func getAppsFlyerUID() -> String {
        return AppsFlyerLib.shared().getAppsFlyerUID() ?? ""
    }
    
    // Get IDFA (sub2)
    func getIDFA() -> String {
        return ASIdentifierManager.shared().advertisingIdentifier.uuidString
    }
    
    // Generate custom link with sub1, sub2 and conversion data parameters
    func getCustomLink(baseURL: String) -> String {
        let appsFlyerUID = getAppsFlyerUID()
        let advertisingID = getIDFA()
        
        // Build URL with base parameters
        var urlComponents = URLComponents(string: baseURL)
        var queryItems: [URLQueryItem] = []
        
        // Add sub1 and sub2
        queryItems.append(URLQueryItem(name: "sub1", value: appsFlyerUID))
        queryItems.append(URLQueryItem(name: "sub2", value: advertisingID))
        
        // Add conversion data parameters
        for (key, value) in conversionData {
            var keyString: String
            if let str = key as? String {
                keyString = str
            } else {
                keyString = String(describing: key)
            }
            
            // Convert value to string
            var valueString: String
            if let str = value as? String {
                valueString = str
            } else if let num = value as? NSNumber {
                valueString = num.stringValue
            } else if let date = value as? Date {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                valueString = formatter.string(from: date)
            } else {
                valueString = String(describing: value)
            }
            
            // URL encode the value
            if let encodedValue = valueString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
                queryItems.append(URLQueryItem(name: keyString, value: encodedValue))
            }
        }
        
        urlComponents?.queryItems = queryItems
        
        guard let finalURL = urlComponents?.url?.absoluteString else {
            // Fallback to simple URL if URLComponents fails
            let fallbackURL = "\(baseURL)?sub1=\(appsFlyerUID)&sub2=\(advertisingID)"
            print("⚠️ Failed to build URL with components, using fallback")
            print("🔗 Custom Link: \(fallbackURL)")
            print("📊 AppsFlyer UID (sub1): \(appsFlyerUID)")
            print("📱 Advertising ID (sub2): \(advertisingID)")
            return fallbackURL
        }
        
        print("🔗 Custom Link: \(finalURL)")
        print("📊 AppsFlyer UID (sub1): \(appsFlyerUID)")
        print("📱 Advertising ID (sub2): \(advertisingID)")
        print("📋 Conversion Data Parameters in URL:")
        for item in queryItems {
            if let value = item.value {
                print("   \(item.name)=\(value)")
            }
        }
        
        return finalURL
    }
    
    // Get conversion data
    func getConversionData() -> [AnyHashable: Any] {
        return conversionData
    }
    
    // Отправка кастомного ивента
    func logEvent() {
        AppsFlyerLib.shared().logEvent("myTestEvent", withValues: nil)
        print("📊 Event sent: myTestEvent")
    }
    
    // Отправка ивента с параметрами (опционально)
    func logEventWithParams(params: [String: Any]) {
        AppsFlyerLib.shared().logEvent("myTestEvent", withValues: params)
        print("📊 Event sent: myTestEvent with params: \(params)")
    }
}

