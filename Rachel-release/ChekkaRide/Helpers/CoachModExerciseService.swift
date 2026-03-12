import Foundation
import Network
import UIKit

class CoachModExerciseService {
    static let shared = CoachModExerciseService()
    
    // Storage keys
    enum StorageKeys {
        static let savedTargetURL = "ProteinsSavedTargetURL"
        static let tempCurrentURL = "ProteinsTempCurrentURL"
        static let savedPathId = "CrabsSavedPathId"
        static let hasShownAlternative = "ProteinsHasShownAlternative"
        static let enforceNative = "flow.enforceNative"
        static let validationPassed = "CrabsValidationPassed"
        static let firstLaunchChoice = "flow.firstLaunchChoice" // "webView" or "nativeApp"
    }
    
    // Configuration - update these values
    private let primaryServerURL = "https://racheldsind.com/bnB7JG"
    private let researchLaunchDate = "2026-2-14" // Format: YYYY-MM-DD
    
    private init() {}
    
    // MARK: - Flag Checks
    
    func shouldEnforceNative() -> Bool {
        return UserDefaults.standard.bool(forKey: StorageKeys.enforceNative)
    }
    
    func hasShownAlternative() -> Bool {
        return UserDefaults.standard.bool(forKey: StorageKeys.hasShownAlternative)
    }
    
    func getFirstLaunchChoice() -> String? {
        return UserDefaults.standard.string(forKey: StorageKeys.firstLaunchChoice)
    }
    
    func setFirstLaunchChoice(_ choice: String) {
        UserDefaults.standard.set(choice, forKey: StorageKeys.firstLaunchChoice)
    }
    
    func isFirstLaunch() -> Bool {
        return getFirstLaunchChoice() == nil
    }
    
    func getSavedURL() -> URL? {
        guard let urlString = UserDefaults.standard.string(forKey: StorageKeys.savedTargetURL),
              let url = URL(string: urlString) else {
            return nil
        }
        return url
    }
    
    func getSavedPathId() -> String? {
        return UserDefaults.standard.string(forKey: StorageKeys.savedPathId)
    }
    
    // MARK: - Date Validation
    
    func coachModCheckDatePublic() -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone.current
        
        guard let launchDate = dateFormatter.date(from: researchLaunchDate) else {
            print("⚠️ Invalid date format: \(researchLaunchDate)")
            return false
        }
        
        let currentDate = Date()
        let isValid = currentDate > launchDate
        
        print("📅 Date Check: Current=\(dateFormatter.string(from: currentDate)), Launch=\(researchLaunchDate), Valid=\(isValid)")
        
        return isValid
    }
    
    // MARK: - Device Check
    
    func isIPad() -> Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }
    
    // MARK: - Internet Check
    
    func checkInternetConnection(completion: @escaping (Bool) -> Void) {
        let monitor = NWPathMonitor()
        let queue = DispatchQueue(label: "InternetCheck")
        var hasInternet = false
        var checkCompleted = false
        
        monitor.pathUpdateHandler = { path in
            guard !checkCompleted else { return }
            checkCompleted = true
            hasInternet = path.status == .satisfied
            monitor.cancel()
            
            DispatchQueue.main.async {
                completion(hasInternet)
            }
        }
        
        monitor.start(queue: queue)
        
        // Timeout: 1 second (NWPathMonitor usually responds instantly)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if !checkCompleted {
                checkCompleted = true
                monitor.cancel()
                completion(false)
            }
        }
    }
    
    // MARK: - Server Request
    
    func coachModRequestServerURL(startURL: String, completion: @escaping (Bool, URL?) -> Void) {
        guard let url = URL(string: startURL) else {
            completion(false, nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 10.0 // Optimized timeout for faster response
        request.httpMethod = "GET"
        
        // Browser-like headers
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.setValue("gzip, deflate, br", forHTTPHeaderField: "Accept-Encoding")
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_6_1 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        request.setValue("max-age=0", forHTTPHeaderField: "Cache-Control")
        request.setValue("1", forHTTPHeaderField: "Upgrade-Insecure-Requests")
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                print("❌ Server request error: \(error.localizedDescription)")
                completion(false, nil)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(false, nil)
                return
            }
            
            let statusCode = httpResponse.statusCode
            print("📡 Server response: \(statusCode)")
            
            // Success: 200-403
            if statusCode >= 200 && statusCode <= 403 {
                let finalURL = httpResponse.url ?? url
                
                // Extract pathId
                if let pathId = self.extractPathId(from: finalURL, htmlData: data) {
                    UserDefaults.standard.set(pathId, forKey: StorageKeys.savedPathId)
                    print("✅ Extracted pathId: \(pathId)")
                }
                
                // Save final URL
                UserDefaults.standard.set(finalURL.absoluteString, forKey: StorageKeys.savedTargetURL)
                UserDefaults.standard.set(true, forKey: StorageKeys.hasShownAlternative)
                
                // Follow redirects if needed
                if finalURL != url {
                    self.followRedirects(from: finalURL) { success, redirectURL in
                        if success, let redirectURL = redirectURL {
                            UserDefaults.standard.set(redirectURL.absoluteString, forKey: StorageKeys.savedTargetURL)
                            completion(true, redirectURL)
                        } else {
                            completion(true, finalURL)
                        }
                    }
                } else {
                    completion(true, finalURL)
                }
            } else {
                // Error: 404, 500, etc.
                print("❌ Server error: \(statusCode)")
                UserDefaults.standard.set(true, forKey: StorageKeys.enforceNative)
                completion(false, nil)
            }
        }
        
        task.resume()
    }
    
    // MARK: - PathId Extraction
    
    private func extractPathId(from url: URL, htmlData: Data? = nil) -> String? {
        // Method 1: Extract from URL query parameters
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems,
           let pathId = queryItems.first(where: { $0.name.lowercased() == "pathid" })?.value {
            return pathId
        }
        
        // Method 2: Extract from HTML using regex patterns
        if let htmlData = htmlData,
           let htmlString = String(data: htmlData, encoding: .utf8) {
            let patterns = [
                "pathid[=:]([^&\\s\"'<>]+)",
                "pathid\"[=:]([^&\\s\"'<>]+)",
                "pathid'[=:]([^&\\s\"'<>]+)"
            ]
            
            for pattern in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                   let match = regex.firstMatch(in: htmlString, range: NSRange(htmlString.startIndex..., in: htmlString)),
                   let range = Range(match.range(at: 1), in: htmlString) {
                    return String(htmlString[range])
                }
            }
        }
        
        return nil
    }
    
    // MARK: - Redirect Handling
    
    private func followRedirects(from url: URL, completion: @escaping (Bool, URL?) -> Void) {
        var request = URLRequest(url: url)
        request.timeoutInterval = 10.0 // Optimized timeout for faster redirect handling
        request.httpMethod = "GET"
        
        // Browser-like headers
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_6_1 like Mac OS X) AppleWebKit/605.1.15", forHTTPHeaderField: "User-Agent")
        
        let task = URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else {
                completion(false, nil)
                return
            }
            
            if let error = error {
                print("❌ Redirect error: \(error.localizedDescription)")
                completion(false, nil)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode >= 200 && httpResponse.statusCode <= 403 else {
                completion(false, nil)
                return
            }
            
            let finalURL = httpResponse.url ?? url
            
            // Extract pathId from redirect URL
            if let pathId = self.extractPathId(from: finalURL, htmlData: data) {
                UserDefaults.standard.set(pathId, forKey: StorageKeys.savedPathId)
            }
            
            completion(true, finalURL)
        }
        
        task.resume()
    }
    
    // MARK: - Fallback Logic
    
    func coachModTryFallbackURL(completion: @escaping (Bool, URL?) -> Void) {
        // Clear broken URL
        UserDefaults.standard.removeObject(forKey: StorageKeys.savedTargetURL)
        
        // Get saved pathId
        guard let pathId = getSavedPathId() else {
            print("⚠️ No pathId available for fallback")
            completion(false, nil)
            return
        }
        
        // Build fallback URL: primaryServerURL + sub1 + sub2 + conversion data + pathId
        // Use getCustomLink to get URL with conversion data, then add pathid
        let baseURLWithParams = AppsFlyerManager.shared.getCustomLink(baseURL: primaryServerURL)
        
        // Add pathid to the URL
        var urlComponents = URLComponents(string: baseURLWithParams)
        if urlComponents?.queryItems == nil {
            urlComponents?.queryItems = []
        }
        urlComponents?.queryItems?.append(URLQueryItem(name: "pathid", value: pathId))
        
        let fallbackURL = urlComponents?.url?.absoluteString ?? "\(primaryServerURL)?sub1=\(AppsFlyerManager.shared.getAppsFlyerUID())&sub2=\(AppsFlyerManager.shared.getIDFA())&pathid=\(pathId)"
        
        print("🔄 Trying fallback URL: \(fallbackURL)")
        print("   PathId: \(pathId)")
        
        // Request fallback URL
        coachModRequestServerURL(startURL: fallbackURL) { success, finalURL in
            if success {
                print("✅ Fallback successful")
            } else {
                print("❌ Fallback failed")
            }
            completion(success, finalURL)
        }
    }
    
    // MARK: - URL Status Check
    
    func coachModCheckURLStatus(url: URL, completion: @escaping (Bool) -> Void) {
        var request = URLRequest(url: url)
        request.timeoutInterval = 5.0
        request.httpMethod = "HEAD"
        
        let task = URLSession.shared.dataTask(with: request) { _, response, error in
            if let error = error {
                completion(false)
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(false)
                return
            }
            
            completion(httpResponse.statusCode >= 200 && httpResponse.statusCode < 400)
        }
        
        task.resume()
    }
}
