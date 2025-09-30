import Foundation
import Combine
import RevenueCat

// Mock RevenueCat service for development (no external dependencies)
class RevenueCatService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isPremiumUser: Bool = false
    @Published var products: [MockStoreProduct] = []
    
    // MARK: - Configuration
    private let premiumEntitlementId = "Pro"
    
    // MARK: - Shared Instance
    static let shared = RevenueCatService()
    
    // MARK: - Initialization
    private init() {
        // Delay initialization significantly to avoid blocking app startup on device
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.updateSubscriptionStatus()
        }
    }
    
    // MARK: - Public Methods
    
    /// Fetches available subscription products (mock implementation)
    func fetchOfferings() {
        // Use background queue to avoid blocking UI
        DispatchQueue.global(qos: .background).async {
            // Mock products for development
            let mockProducts = [
                MockStoreProduct(id: "monthly", name: "Monthly Premium", price: "4.99", period: "Monthly"),
                MockStoreProduct(id: "yearly", name: "Yearly Premium", price: "39.99", period: "Yearly")
            ]
            
            DispatchQueue.main.async {
                self.products = mockProducts
                print("🔧 Mock: Fetched \(self.products.count) mock products")
            }
        }
    }
    
    /// Initiates purchase flow for selected product
    /// - Parameter product: The MockStoreProduct to purchase
    func purchase(product: MockStoreProduct) {
        Task {
            // Mock purchase implementation for development
            await MainActor.run {
                // Simulate successful purchase
                self.isPremiumUser = true
                print("✅ Mock Purchase successful! User premium status: \(self.isPremiumUser)")
            }
        }
    }
    
    /// Checks and updates the user's Pro entitlement status (mock implementation)
    func updateSubscriptionStatus() {
        // Use background queue to avoid any potential blocking
        DispatchQueue.global(qos: .utility).async {
            DispatchQueue.main.async {
                // Mock: Always set to false for development
                self.isPremiumUser = false
                print("🔧 Mock: Premium status set to false (development mode)")
            }
        }
    }
    
    /// Restores previous purchases (mock implementation)
    func restorePurchases() {
        print("🔧 Mock: Simulating purchase restoration")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            print("✅ Mock: Purchases restored successfully")
            self.updateSubscriptionStatus()
        }
    }
}

// MARK: - Mock Data Models

protocol StoreProductProtocol {
    var id: String { get }
    var productIdentifier: String { get }
    var displayName: String { get }
    var price: Double { get }
    var subscriptionPeriod: String { get }
}

struct MockStoreProduct: Identifiable, StoreProductProtocol {
    let id: String
    let productIdentifier: String
    let displayName: String
    let price: Double
    let subscriptionPeriod: String
    
    init(id: String, name: String, price: String, period: String = "Monthly") {
        self.id = id
        self.productIdentifier = id
        self.displayName = name
        self.price = Double(price.replacingOccurrences(of: "$", with: "")) ?? 0.0
        self.subscriptionPeriod = period
    }
}



struct SubscriptionOffering: Identifiable, Codable {
    let id: String
    let title: String
    let subtitle: String
    let price: String
    let pricePerMonth: String
    let duration: String
    let isPopular: Bool
}

struct PremiumFeature: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
}

// MARK: - Error Handling

enum PurchaseError: Error, LocalizedError {
    case fetchFailed(String)
    case purchaseFailed(String)
    case restoreFailed(String)
    case userCancelled
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .fetchFailed(let message):
            return "Failed to fetch offerings: \(message)"
        case .purchaseFailed(let message):
            return "Purchase failed: \(message)"
        case .restoreFailed(let message):
            return "Restore failed: \(message)"
        case .userCancelled:
            return "Purchase was cancelled"
        case .networkError:
            return "Network error occurred"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .fetchFailed, .networkError:
            return "Please check your internet connection and try again."
        case .purchaseFailed:
            return "Please try again or contact support if the issue persists."
        case .restoreFailed:
            return "Make sure you're signed in with the same Apple ID used for the original purchase."
        case .userCancelled:
            return nil
        }
    }
}

// MARK: - Usage Examples
/*
 
 Basic Usage:
 
 // Check subscription status
 let hasAccess = RevenueCatService.shared.hasPremiumAccess()
 
 // Fetch available offerings
 await RevenueCatService.shared.fetchOfferings()
 
 // Purchase a subscription
 let success = await RevenueCatService.shared.purchase(offering)
 
 // Restore purchases
 let restored = await RevenueCatService.shared.restorePurchases()
 
 Mock Functions for Testing:
 
 // Simple mock purchase (no API calls)
 RevenueCatService.shared.purchaseSubscription()
 
 // Check premium status
 let isPremium = RevenueCatService.shared.checkIfUserIsPremium()
 
 // Toggle for testing both states
 RevenueCatService.shared.togglePremiumStatus()
 
 // Reset to free user
 RevenueCatService.shared.resetToFreeUser()
 
 SwiftUI Integration:
 
 @StateObject private var revenueCat = RevenueCatService.shared
 
 var body: some View {
     VStack {
         if revenueCat.checkIfUserIsPremium() {
             Text("Premium User 🎉")
                 .foregroundColor(.gold)
         } else {
             Button("Upgrade to Premium") {
                 revenueCat.purchaseSubscription() // Mock purchase
             }
         }
         
         // Debug toggle for testing
         Button("Toggle Premium (Debug)") {
             revenueCat.togglePremiumStatus()
         }
     }
 }
 
 */