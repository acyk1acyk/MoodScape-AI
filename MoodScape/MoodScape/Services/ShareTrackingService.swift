import Foundation

class ShareTrackingService {
    static let shared = ShareTrackingService()
    
    private let userDefaults = UserDefaults.standard
    private let sharesCountKey = "SharesCount"
    
    private init() {}
    
    func incrementShareCount() {
        let currentCount = userDefaults.integer(forKey: sharesCountKey)
        userDefaults.set(currentCount + 1, forKey: sharesCountKey)
        print("📤 Share count incremented to: \(currentCount + 1)")
    }
    
    func getShareCount() -> Int {
        return userDefaults.integer(forKey: sharesCountKey)
    }
    
    func resetShareCount() {
        userDefaults.set(0, forKey: sharesCountKey)
    }
}