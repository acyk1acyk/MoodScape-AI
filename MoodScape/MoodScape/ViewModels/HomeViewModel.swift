import Foundation
import SwiftUI
import CoreLocation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var detectedMood: String = "Not analyzed yet"
    @Published var recommendedPlaces: [Place] = []
    @Published var isAnalyzing: Bool = false
    @Published var analysisError: String?
    @Published var currentLocation: CLLocation?
    
    // NEW: Store analysis profile for detailed view
    @Published var lastAnalysisProfile: EmotionalProfile?
    @Published var lastDrawingPaths: [DrawingPath] = []
    
    // MARK: - Place Loading Properties
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    

    
    // MARK: - Service References (SUBMISSION MODE - Minimal services)
    private let moodAnalysisEngine = MoodAnalysisEngine.self
    private let persistenceService = PersistenceService.shared
    
    // SUBMISSION MODE: No cancellables needed
    
    // MARK: - Initialization
    init() {
        setupLocationObserver()
        
        // SUBMISSION MODE: Disable all API calls for fast, reliable performance
        print("🚀 HomeViewModel: Initialized in SUBMISSION MODE - using mock data only")
        
        // No location permission requests for submission
        // No API testing for submission
    }
    
    // MARK: - Main Coordination Function
    
    /// Coordinates all services to analyze drawing and fetch place recommendations
    /// - Parameter drawingPaths: Array of drawing paths from the canvas
    func analyzeDrawingAndFetchRecommendations(paths: [DrawingPath]) async {
        guard !paths.isEmpty else {
            analysisError = "No drawing to analyze. Please draw something first."
            return
        }
        
        isAnalyzing = true
        analysisError = nil
        
        do {
            let startTime = Date()
            
            // Step 1: Analyze mood from drawing (fast, local operation)
            let mood = await analyzeMood(from: paths)
            detectedMood = mood
            print("✅ Mood analyzed: \(mood)")
            
            // Steps 2 & 3: Run Storyblok and Location requests concurrently for better performance
            async let categoriesTask = fetchPlaceCategories(for: mood)
            async let locationTask = getCurrentLocation()
            
            let (categories, userLocation) = await (categoriesTask, locationTask)
            currentLocation = userLocation
            
            print("✅ Categories fetched: \(categories)")
            print("✅ Location obtained: \(userLocation?.coordinate.latitude ?? 0), \(userLocation?.coordinate.longitude ?? 0)")
            
            // Step 4: Fetch nearby places from Foursquare
            let places = await fetchNearbyPlaces(categories: categories, location: userLocation)
            recommendedPlaces = places
            
            let totalDuration = Date().timeIntervalSince(startTime)
            print("✅ Complete analysis finished in \(String(format: "%.2f", totalDuration))s with \(places.count) places")
            
            // Step 5: Save the complete session to persistence ONLY if we have successful recommendations
            if !places.isEmpty {
                await saveDrawingSession(
                    drawingPaths: paths,
                    mood: mood,
                    places: places,
                    location: userLocation
                )
                print("✅ Drawing session saved to history with \(places.count) place recommendations")
            } else {
                print("⚠️ Drawing session NOT saved - no place recommendations found")
            }
            
            isAnalyzing = false
            
        } catch {
            analysisError = "Analysis failed: \(error.localizedDescription)"
            isAnalyzing = false
            print("❌ Analysis failed: \(error)")
        }
    }
    
    // MARK: - Individual Service Methods
    
    private func analyzeMood(from paths: [DrawingPath]) async -> String {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let (mood, profile) = self.moodAnalysisEngine.detectMoodWithProfile(from: paths)
                
                // Store the analysis profile and paths for detailed view
                DispatchQueue.main.async {
                    self.lastAnalysisProfile = profile
                    self.lastDrawingPaths = paths
                }
                
                continuation.resume(returning: mood)
            }
        }
    }
    
    private func fetchPlaceCategories(for mood: String) async -> String {
        print("📡 HomeViewModel: Fetching categories from Storyblok for mood: \(mood)")
        
        // Try to get categories from Storyblok first
        let storyblokCategories = await StoryblokService.shared.fetchPlaceCategories(for: mood)
        
        if !storyblokCategories.isEmpty && storyblokCategories != getFallbackCategories(for: mood) {
            print("✅ HomeViewModel: Using Storyblok categories: \(storyblokCategories)")
            return storyblokCategories
        } else {
            // Fall back to local categories for fast performance
            let fallbackCategories = getFallbackCategories(for: mood)
            print("🔄 HomeViewModel: Using fallback categories: \(fallbackCategories)")
            return fallbackCategories
        }
    }
    
    private func getCurrentLocation() async -> CLLocation? {
        // SUBMISSION MODE: Always use mock location for reliable performance
        let mockLocation = CLLocation(latitude: 37.7749, longitude: -122.4194) // San Francisco
        print("🚀 Mock: Using San Francisco coordinates for submission")
        return mockLocation
    }
    
    private func fetchNearbyPlaces(categories: String, location: CLLocation?) async -> [Place] {
        isLoading = true
        errorMessage = nil
        
        // Use fast mock data for app submission
        let mockPlaces = getMockPlaces(for: categories)
        
        // Simulate quick loading for better UX
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        isLoading = false
        print("✅ Mock: Generated \(mockPlaces.count) place recommendations for submission")
        
        return mockPlaces
    }
    
    private func getMockPlaces(for categories: String) -> [Place] {
        // Use RecommendationEngine to get mood-specific places with high variance
        let recommendedCategories = RecommendationEngine.getRecommendations(for: detectedMood)
        
        // Generate diverse mock places based on recommended categories
        var mockPlaces: [Place] = []
        
        for (index, category) in recommendedCategories.enumerated() {
            let places = generatePlacesForCategory(category, index: index)
            mockPlaces.append(contentsOf: places)
        }
        
        // Shuffle to add variety and return top results
        return Array(mockPlaces.shuffled().prefix(4))
    }
    
    private func generatePlacesForCategory(_ category: String, index: Int) -> [Place] {
        let baseLatitude = 37.7749 + Double.random(in: -0.01...0.01)
        let baseLongitude = -122.4194 + Double.random(in: -0.01...0.01)
        
        switch category.lowercased() {
        case "cafe":
            return [
                Place(
                    id: "cafe_\(index)_1",
                    name: ["Artisan Coffee Co.", "Mood Brew Cafe", "Serenity Coffee", "Focus Grounds"][index % 4],
                    category: "cafe",
                    address: "\(100 + index * 50) Coffee Street, San Francisco, CA",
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
            return [
                Place(
                    id: "park_\(index)_1",
                    name: ["Golden Gate Park", "Peaceful Gardens", "Adventure Trail Park", "Zen Nature Reserve"][index % 4],
                    category: "park",
                    address: "\(200 + index * 75) Park Avenue, San Francisco, CA",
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
            return [
                Place(
                    id: "gym_\(index)_1",
                    name: ["PowerFit Gym", "Energy Zone", "Strength Studio", "Active Life Fitness"][index % 4],
                    category: "gym",
                    address: "\(300 + index * 60) Fitness Blvd, San Francisco, CA",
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
            return [
                Place(
                    id: "library_\(index)_1",
                    name: ["Central Library", "Quiet Study Hall", "Focus Library", "Wisdom Center"][index % 4],
                    category: "library",
                    address: "\(400 + index * 45) Knowledge Way, San Francisco, CA",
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
            return [
                Place(
                    id: "restaurant_\(index)_1",
                    name: ["Mood Bistro", "Social Kitchen", "Happy Eats", "Celebration Dining"][index % 4],
                    category: "restaurant",
                    address: "\(500 + index * 80) Dining Street, San Francisco, CA",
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
            return [
                Place(
                    id: "fun_\(index)_1",
                    name: ["Adventure Zone", "Fun Central", "Entertainment Hub", "Joy Palace"][index % 4],
                    category: "fun",
                    address: "\(600 + index * 90) Fun Avenue, San Francisco, CA",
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
            return [
                Place(
                    id: "art_\(index)_1",
                    name: ["Modern Art Gallery", "Creative Space", "Inspiration Museum", "Cultural Center"][index % 4],
                    category: "art",
                    address: "\(700 + index * 55) Art District, San Francisco, CA",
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
            return [
                Place(
                    id: "wellness_\(index)_1",
                    name: ["Zen Spa", "Mindful Wellness", "Calm Retreat", "Healing Center"][index % 4],
                    category: "wellness",
                    address: "\(800 + index * 65) Wellness Way, San Francisco, CA",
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
            return [
                Place(
                    id: "shopping_\(index)_1",
                    name: ["Mood Mall", "Happy Shopping Center", "Energy Retail", "Social Marketplace"][index % 4],
                    category: "shopping",
                    address: "\(900 + index * 70) Shopping Plaza, San Francisco, CA",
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
    
    private func saveDrawingSession(
        drawingPaths: [DrawingPath],
        mood: String,
        places: [Place],
        location: CLLocation?
    ) async {
        // Validate that we have complete data before saving
        guard !drawingPaths.isEmpty,
              !mood.isEmpty,
              !places.isEmpty else {
            print("⚠️ Skipping save - incomplete data: paths=\(drawingPaths.count), mood='\(mood)', places=\(places.count)")
            return
        }
        
        persistenceService.saveDrawingEntry(
            drawingPaths: drawingPaths,
            detectedMood: mood,
            recommendedPlaces: places,
            userLocation: location
        )
        
        print("✅ Successfully saved complete drawing session to history")
    }
    
    // MARK: - Helper Methods
    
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
        print("🚀 SUBMISSION MODE: Location observers disabled")
    }
    
    private func requestLocationPermissionIfNeeded() {
        print("🏠 HomeViewModel: SUBMISSION MODE - Location permission disabled")
    }
    

    
    // MARK: - Public Helper Methods
    
    /// Clears current analysis results
    func clearResults() {
        detectedMood = "Not analyzed yet"
        recommendedPlaces = []
        analysisError = nil
        errorMessage = nil
        isLoading = false
    }
    
    /// Clears error message
    func clearErrorMessage() {
        errorMessage = nil
    }
    
    /// Requests location permission manually
    func requestLocationPermission() {
        print("🚀 SUBMISSION MODE: Location permission disabled - using mock location")
        // No actual permission request for submission
    }
    

    
    /// Gets mood emoji for display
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
        // Legacy mood mappings for backward compatibility
        case "peaceful": return "leaf.fill"
        case "joyful", "optimistic": return "sun.max.fill"
        case "melancholy", "melancholic": return "cloud.drizzle.fill"
        case "passionate": return "heart.fill"
        case "intense": return "exclamationmark.triangle.fill"
        case "contemplative": return "brain.head.profile"
        case "balanced", "gentle": return "heart.fill"
        case "busy": return "timer.circle.fill"
        case "anxious", "worried": return "wind"
        case "tired", "exhausted": return "moon.zzz.fill"
        case "frustrated": return "bolt.horizontal.fill"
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
        // Legacy mood mappings for backward compatibility
        case "peaceful": return .teal
        case "joyful", "optimistic": return .yellow
        case "melancholy", "melancholic": return .blue
        case "passionate": return .red
        case "intense": return .purple
        case "contemplative": return .indigo
        case "balanced", "gentle": return .green
        case "busy": return .pink
        default: return .gray
        }
    }
}

// MARK: - Usage Examples
/*
 
 SwiftUI Integration:
 
 struct HomeView: View {
     @StateObject private var viewModel = HomeViewModel()
     
     var body: some View {
         VStack {
             DrawingCanvasView { drawingPaths in
                 Task {
                     await viewModel.analyzeDrawingAndFetchRecommendations(paths: drawingPaths)
                 }
             }
             
             if viewModel.isAnalyzing {
                 ProgressView("Analyzing your mood...")
             } else {
                 Text("Mood: \(viewModel.detectedMood)")
                 
                 ForEach(viewModel.recommendedPlaces) { place in
                     Text(place.name)
                 }
             }
         }
     }
 }
 
 */