import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isPremiumUser: Bool = false
    @Published var products: [MockStoreProduct] = []
    @Published var isLoading: Bool = false
    @Published var userName: String = "User"
    @Published var userBio: String = "Express mood through art, connect the world through emotions"
    @Published var userIcon: String = "person.fill"
    @Published var userColor: ProfileColor = .teal
    
    // MARK: - Services
    private let revenueCatService = RevenueCatService.shared
    private let userProfileService = UserProfileService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupBindings()
    }
    
    // MARK: - Private Methods
    private func setupBindings() {
        // Bind to RevenueCatService properties
        revenueCatService.$isPremiumUser
            .receive(on: DispatchQueue.main)
            .assign(to: \.isPremiumUser, on: self)
            .store(in: &cancellables)
        
        revenueCatService.$products
            .receive(on: DispatchQueue.main)
            .assign(to: \.products, on: self)
            .store(in: &cancellables)
        
        // Bind to UserProfileService properties
        userProfileService.$userProfile
            .receive(on: DispatchQueue.main)
            .sink { [weak self] profile in
                self?.userName = profile.name
                self?.userBio = profile.bio
                self?.userIcon = profile.profileIcon
                self?.userColor = profile.profileColor
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// Fetches offerings and updates subscription status
    func loadSubscriptionData() {
        guard !isLoading else { return } // Prevent multiple simultaneous loads
        isLoading = true
        
        // Use background queue for faster response
        DispatchQueue.global(qos: .userInitiated).async {
            // Fetch offerings
            self.revenueCatService.fetchOfferings()
            
            // Update subscription status
            self.revenueCatService.updateSubscriptionStatus()
            
            // Complete loading faster
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.isLoading = false
            }
        }
    }
    
    /// Initiates purchase for selected product
    /// - Parameter product: The MockStoreProduct to purchase
    func purchaseProduct(_ product: MockStoreProduct) {
        guard !isLoading else { return }
        isLoading = true
        revenueCatService.purchase(product: product)
        
        // Reset loading state faster for better UX
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isLoading = false
        }
    }
    
    /// Restores previous purchases
    func restorePurchases() {
        guard !isLoading else { return }
        isLoading = true
        revenueCatService.restorePurchases()
        
        // Faster restore completion
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isLoading = false
        }
    }
    
    /// Purchases the default subscription (first available product)
    func purchaseSubscription() {
        guard let firstProduct = products.first else {
            print("⚠️ No subscription products available")
            return
        }
        
        purchaseProduct(firstProduct)
    }
    
    /// Formats product price for display
    /// - Parameter product: The MockStoreProduct
    /// - Returns: Formatted price string
    func formattedPrice(for product: MockStoreProduct) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: product.price)) ?? "$0.00"
    }
    
    /// Gets subscription period for product
    /// - Parameter product: The MockStoreProduct
    /// - Returns: Subscription period string
    func subscriptionPeriod(for product: MockStoreProduct) -> String {
        return product.subscriptionPeriod
    }
    
    // MARK: - Profile Management
    
    /// Loads current user profile data
    func loadUserProfile() {
        let profile = userProfileService.userProfile
        userName = profile.name
        userBio = profile.bio
        userIcon = profile.profileIcon
        userColor = profile.profileColor
    }
    
    /// Updates user profile information
    /// - Parameters:
    ///   - name: User's display name
    ///   - bio: User's bio/tagline
    ///   - icon: Profile icon system name
    ///   - color: Profile color theme
    func updateProfile(name: String, bio: String, icon: String, color: ProfileColor) {
        let updatedProfile = UserProfile(
            name: name,
            bio: bio,
            profileIcon: icon,
            profileColor: color,
            joinDate: userProfileService.userProfile.joinDate,
            customProfileImageData: userProfileService.userProfile.customProfileImageData
        )
        userProfileService.updateProfile(updatedProfile)
    }
}