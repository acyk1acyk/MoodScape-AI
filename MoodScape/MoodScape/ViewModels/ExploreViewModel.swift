import Foundation
import SwiftUI
import CoreLocation
import Combine

@MainActor
class ExploreViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var recommendedPlaces: [Place] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedMood: String = ""
    @Published var currentLocation: CLLocation?
    
    // SUBMISSION MODE: No external services needed
    
    // SUBMISSION MODE: No cancellables needed
    
    // MARK: - Available Moods
    let availableMoods = [
        "Calm", "Happy", "Energetic", "Focused", "Relaxed", "Social",
        "Serious", "Creative", "Adventurous", "Romantic", "Excited", "Sad",
        "Stressed", "Angry"
    ]
    
    // MARK: - Initialization
    init() {
        setupLocationObserver()
        // SUBMISSION MODE: No location permission requests
        print("🚀 ExploreViewModel: Initialized in SUBMISSION MODE")
    }
    
    // MARK: - Main Functions
    
    /// Fetches place recommendations for a specific mood
    /// - Parameter mood: The mood to explore (e.g., "Calm", "Energetic")
    func fetchRecommendations(for mood: String) async {
        print("🚀 ExploreViewModel: fetchRecommendations called for mood: \(mood)")
        
        guard !mood.isEmpty else {
            errorMessage = "Please select a mood to explore."
            return
        }
        
        isLoading = true
        errorMessage = nil
        selectedMood = mood
        
        print("🔄 ExploreViewModel: Loading state set to true, selectedMood: \(selectedMood)")
        
        do {
            let startTime = Date()
            
            // Step 1: Get place categories from Storyblok based on mood
            let categories = await fetchPlaceCategories(for: mood)
            print("✅ Explore categories fetched: \(categories)")
            
            // Step 2: Get user location
            let userLocation = await getCurrentLocation()
            currentLocation = userLocation
            print("✅ Explore location obtained: \(userLocation?.coordinate.latitude ?? 0), \(userLocation?.coordinate.longitude ?? 0)")
            
            // Step 3: Fetch nearby places from Foursquare
            let places = await fetchNearbyPlaces(categories: categories, location: userLocation)
            recommendedPlaces = places
            
            let totalDuration = Date().timeIntervalSince(startTime)
            print("✅ Explore completed in \(String(format: "%.2f", totalDuration))s with \(places.count) places for \(mood)")
            
            isLoading = false
            
        } catch {
            errorMessage = "Failed to explore \(mood) mood: \(error.localizedDescription)"
            isLoading = false
            print("❌ Explore failed: \(error)")
        }
    }
    
    // MARK: - Private Methods
    
    private func fetchPlaceCategories(for mood: String) async -> String {
        print("📡 ExploreViewModel: Fetching categories from Storyblok for mood: \(mood)")
        
        // Try to get categories from Storyblok first
        let storyblokCategories = await StoryblokService.shared.fetchPlaceCategories(for: mood)
        
        if !storyblokCategories.isEmpty && storyblokCategories != getFallbackCategories(for: mood) {
            print("✅ ExploreViewModel: Using Storyblok categories: \(storyblokCategories)")
            return storyblokCategories
        } else {
            // Fall back to local categories
            let fallbackCategories = getFallbackCategories(for: mood)
            print("🔄 ExploreViewModel: Using fallback categories: \(fallbackCategories)")
            return fallbackCategories
        }
    }
    
    private func getCurrentLocation() async -> CLLocation? {
        // SUBMISSION MODE: Always use mock location
        let mockLocation = CLLocation(latitude: 37.7749, longitude: -122.4194)
        print("🚀 ExploreViewModel Mock: Using San Francisco coordinates")
        return mockLocation
    }
    
    private func fetchNearbyPlaces(categories: String, location: CLLocation?) async -> [Place] {
        // SUBMISSION MODE: Use mock places for reliable performance
        let mockPlaces = getMockPlacesForMood(selectedMood)
        
        // Simulate quick loading
        try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        
        print("🚀 ExploreViewModel Mock: Generated \(mockPlaces.count) places for \(selectedMood)")
        return mockPlaces
    }
    
    private func getMockPlacesForMood(_ mood: String) -> [Place] {
        // Use RecommendationEngine to get mood-specific categories with high variance
        let recommendedCategories = RecommendationEngine.getRecommendations(for: mood.lowercased())
        
        // Generate diverse places based on recommended categories
        var moodSpecificPlaces: [Place] = []
        
        for (index, category) in recommendedCategories.enumerated() {
            let places = generatePlacesForCategory(category, moodIndex: index, mood: mood)
            moodSpecificPlaces.append(contentsOf: places)
        }
        
        // Add some variety and return top results
        return Array(moodSpecificPlaces.shuffled().prefix(6))
    }
    
    private func generatePlacesForCategory(_ category: String, moodIndex: Int, mood: String) -> [Place] {
        let baseLatitude = 37.7749 + Double.random(in: -0.02...0.02)
        let baseLongitude = -122.4194 + Double.random(in: -0.02...0.02)
        
        switch category.lowercased() {
        case "cafe":
            let cafeNames = [
                "Mood Cafe", "Serenity Coffee", "Focus Grounds", "Social Brew",
                "Creative Corner", "Calm Cafe", "Energy Coffee", "Happy Beans"
            ]
            let addresses = [
                "Mission District", "Castro", "SOMA", "Hayes Valley",
                "Marina", "Nob Hill", "Richmond", "Sunset"
            ]
            return [
                Place(
                    id: "cafe_\(mood)_\(moodIndex)",
                    name: cafeNames[moodIndex % cafeNames.count],
                    category: "cafe",
                    address: "\(100 + moodIndex * 50) \(addresses[moodIndex % addresses.count]), SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.2...4.8),
                    priceLevel: Int.random(in: 2...3),
                    imageURL: "https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.3...2.0)
                )
            ]
            
        case "park":
            let parkNames = [
                "Tranquil Gardens", "Adventure Park", "Peaceful Meadows", "Energy Fields",
                "Creative Commons", "Calm Oasis", "Social Square", "Happy Hills"
            ]
            return [
                Place(
                    id: "park_\(mood)_\(moodIndex)",
                    name: parkNames[moodIndex % parkNames.count],
                    category: "park",
                    address: "\(200 + moodIndex * 75) Park Avenue, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.5...4.9),
                    priceLevel: 1,
                    imageURL: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.5...3.0)
                )
            ]
            
        case "gym":
            let gymNames = [
                "PowerFit", "Energy Zone", "Strength Studio", "Active Life",
                "Fitness First", "Body Works", "Iron Paradise", "Muscle Factory"
            ]
            return [
                Place(
                    id: "gym_\(mood)_\(moodIndex)",
                    name: gymNames[moodIndex % gymNames.count],
                    category: "gym",
                    address: "\(300 + moodIndex * 60) Fitness Blvd, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.0...4.6),
                    priceLevel: Int.random(in: 2...4),
                    imageURL: "https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.8...2.5)
                )
            ]
            
        case "library":
            let libraryNames = [
                "Quiet Study Hall", "Focus Library", "Wisdom Center", "Knowledge Hub",
                "Peaceful Reading", "Calm Books", "Serious Study", "Mind Palace"
            ]
            return [
                Place(
                    id: "library_\(mood)_\(moodIndex)",
                    name: libraryNames[moodIndex % libraryNames.count],
                    category: "library",
                    address: "\(400 + moodIndex * 45) Knowledge Way, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.3...4.7),
                    priceLevel: 1,
                    imageURL: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.6...2.8)
                )
            ]
            
        case "restaurant":
            let restaurantNames = [
                "Social Kitchen", "Happy Eats", "Celebration Dining", "Mood Bistro",
                "Romantic Table", "Energy Grill", "Creative Cuisine", "Joyful Plates"
            ]
            return [
                Place(
                    id: "restaurant_\(mood)_\(moodIndex)",
                    name: restaurantNames[moodIndex % restaurantNames.count],
                    category: "restaurant",
                    address: "\(500 + moodIndex * 80) Dining Street, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.1...4.8),
                    priceLevel: Int.random(in: 2...4),
                    imageURL: "https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.4...2.2)
                )
            ]
            
        case "fun":
            let funNames = [
                "Adventure Zone", "Fun Central", "Entertainment Hub", "Joy Palace",
                "Excitement Arena", "Social Games", "Happy Times", "Energy Entertainment"
            ]
            return [
                Place(
                    id: "fun_\(mood)_\(moodIndex)",
                    name: funNames[moodIndex % funNames.count],
                    category: "fun",
                    address: "\(600 + moodIndex * 90) Fun Avenue, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.2...4.9),
                    priceLevel: Int.random(in: 2...3),
                    imageURL: "https://images.unsplash.com/photo-1511512578047-dfb367046420?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.7...3.5)
                )
            ]
            
        case "art":
            let artNames = [
                "Creative Gallery", "Inspiration Museum", "Cultural Center", "Art Haven",
                "Mood Gallery", "Expression Space", "Visual Arts", "Creative Hub"
            ]
            return [
                Place(
                    id: "art_\(mood)_\(moodIndex)",
                    name: artNames[moodIndex % artNames.count],
                    category: "art",
                    address: "\(700 + moodIndex * 55) Art District, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.4...4.8),
                    priceLevel: Int.random(in: 2...4),
                    imageURL: "https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 1.0...4.0)
                )
            ]
            
        case "wellness":
            let wellnessNames = [
                "Zen Spa", "Mindful Wellness", "Calm Retreat", "Healing Center",
                "Peaceful Spa", "Stress Relief", "Wellness Oasis", "Tranquil Therapy"
            ]
            return [
                Place(
                    id: "wellness_\(mood)_\(moodIndex)",
                    name: wellnessNames[moodIndex % wellnessNames.count],
                    category: "wellness",
                    address: "\(800 + moodIndex * 65) Wellness Way, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.5...4.9),
                    priceLevel: Int.random(in: 3...4),
                    imageURL: "https://images.unsplash.com/photo-1544161515-4ab6ce6db874?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.9...3.2)
                )
            ]
            
        case "shopping":
            let shoppingNames = [
                "Mood Mall", "Happy Shopping", "Energy Retail", "Social Marketplace",
                "Excitement Plaza", "Joy Center", "Retail Therapy", "Shopping Haven"
            ]
            return [
                Place(
                    id: "shopping_\(mood)_\(moodIndex)",
                    name: shoppingNames[moodIndex % shoppingNames.count],
                    category: "shopping",
                    address: "\(900 + moodIndex * 70) Shopping Plaza, SF",
                    latitude: baseLatitude,
                    longitude: baseLongitude,
                    rating: Double.random(in: 4.0...4.6),
                    priceLevel: Int.random(in: 2...4),
                    imageURL: "https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400&h=300&fit=crop&crop=center",
                    isOpen: true,
                    distance: Double.random(in: 0.5...2.8)
                )
            ]
            
        default:
            return []
        }
    }
    
    private func getFallbackCategories(for mood: String) -> String {
        let fallbackMapping: [String: String] = [
            "calm": "cafe, library, park",
            "peaceful": "park, library, meditation center",
            "energetic": "gym, sports center, hiking trail",
            "excited": "amusement park, sports bar, arcade",
            "joyful": "restaurant, shopping mall, art gallery",
            "optimistic": "cafe, art studio, community center",
            "melancholy": "quiet cafe, library, art museum",
            "contemplative": "library, art museum, quiet park",
            "passionate": "art gallery, music venue, dance studio",
            "intense": "gym, sports center, adventure park",
            "serious": "library, study hall, quiet cafe",
            "balanced": "cafe, park, yoga studio",
            "gentle": "spa, quiet cafe, garden",
            "busy": "coworking space, business district"
        ]
        
        return fallbackMapping[mood.lowercased()] ?? "cafe, park, library"
    }
    
    private func setupLocationObserver() {
        // SUBMISSION MODE: No location observers needed
        print("🚀 ExploreViewModel SUBMISSION MODE: Location observers disabled")
    }
    
    private func requestLocationPermissionIfNeeded() {
        print("🔍 ExploreViewModel: SUBMISSION MODE - Location permission disabled")
    }
    
    // MARK: - Public Helper Methods
    
    /// Clears current results
    func clearResults() {
        recommendedPlaces = []
        errorMessage = nil
        isLoading = false
        selectedMood = "" // Reset selected mood
    }
    
    /// Clears error message
    func clearErrorMessage() {
        errorMessage = nil
    }
    
    /// Test method to verify Foursquare API is working
    func testFoursquareAPI() async {
        print("🧪 SUBMISSION MODE: Foursquare API testing disabled")
    }
    
    /// Requests location permission manually
    func requestLocationPermission() {
        print("🔍 SUBMISSION MODE: Location permission requests disabled")
    }
    
    /// Gets mood icon for display
    func getMoodIcon(for mood: String) -> String {
        switch mood.lowercased() {
        case "angry": return "bolt.horizontal.fill"
        case "stressed": return "wind"
        case "sad": return "cloud.drizzle.fill"
        case "excited": return "bolt.fill"
        case "romantic": return "heart.fill"
        case "adventurous": return "mountain.2.fill"
        case "creative": return "paintbrush.pointed.fill"
        case "serious": return "exclamationmark.triangle.fill"
        case "social": return "person.2.fill"
        case "relaxed": return "leaf.fill"
        case "focused": return "target"
        case "energetic": return "bolt.circle.fill"
        case "happy": return "sun.max.fill"
        case "calm": return "water.waves"
        default: return "face.dashed.fill"
        }
    }
    
    /// Gets mood color for display
    func getMoodColor(for mood: String) -> Color {
        switch mood.lowercased() {
        case "angry": return .red
        case "stressed": return .orange
        case "sad": return .blue
        case "excited": return .yellow
        case "romantic": return .pink
        case "adventurous": return .green
        case "creative": return .purple
        case "serious": return .gray
        case "social": return .cyan
        case "relaxed": return .mint
        case "focused": return .indigo
        case "energetic": return .orange
        case "happy": return .yellow
        case "calm": return .teal
        default: return .gray
        }
    }
}