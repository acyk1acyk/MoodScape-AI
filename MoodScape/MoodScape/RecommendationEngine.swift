import Foundation

/// Advanced on-device recommendation engine that maps moods to place categories
/// with time-of-day context, Storyblok CMS integration, and sophisticated scoring algorithms
struct RecommendationEngine {
    
    // MARK: - Mood to Place Category Mappings
    
    /// Enhanced mood-to-category mapping with high variance for distinct user experiences
    /// Each mood maps to 3-4 unique place categories to maximize differentiation
    static let moodToCategoryMapping: [String: [String]] = [
        // Negative/Challenging Moods - Focus on therapeutic and release activities
        "angry": ["gym", "wellness", "park"],
        // Physical release, therapeutic calm, nature therapy
        
        "stressed": ["wellness", "cafe", "park", "library"],
        // Direct stress relief, quiet comfort, peaceful nature, silent retreat
        
        "sad": ["park", "library", "wellness", "cafe"],
        // Nature healing, quiet reflection, therapeutic support, gentle comfort
        
        // High Energy/Positive Moods - Focus on excitement and celebration
        "excited": ["fun", "restaurant", "cafe", "shopping"],
        // Entertainment, celebration dining, social buzz, retail therapy
        
        "energetic": ["gym", "fun", "shopping", "park"],
        // Physical activity, active entertainment, dynamic shopping, outdoor energy
        
        "adventurous": ["park", "fun", "gym", "art"],
        // Outdoor exploration, novel experiences, physical challenges, cultural discovery
        
        "happy": ["fun", "park", "restaurant", "shopping"],
        // Joyful activities, nature celebration, social dining, pleasurable shopping
        
        // Social/Romantic Moods - Focus on connection and intimacy
        "social": ["fun", "cafe", "restaurant", "shopping"],
        // Group entertainment, conversation spaces, social dining, shared experiences
        
        "romantic": ["restaurant", "art", "park", "cafe"],
        // Intimate dining, cultural romance, scenic walks, cozy atmosphere
        
        // Calm/Focused Moods - Focus on tranquility and concentration
        "relaxed": ["park", "wellness", "cafe", "library"],
        // Natural peace, spa tranquility, gentle ambiance, quiet comfort
        
        "focused": ["library", "cafe", "wellness", "art"],
        // Deep concentration, productive quiet, mental clarity, inspiring focus
        
        "calm": ["park", "wellness", "library", "cafe"],
        // Serene nature, therapeutic calm, peaceful silence, gentle social
        
        // Creative/Thoughtful Moods - Focus on inspiration and contemplation
        "creative": ["art", "cafe", "library", "park"],
        // Artistic inspiration, creative atmosphere, research resources, natural muse
        
        "serious": ["library", "cafe", "wellness", "art"]
        // Deep thinking, contemplative spaces, mindful reflection, cultural depth
    ]
    
    // MARK: - Time-of-Day Context Mappings
    
    /// Time-based adjustments for mood recommendations with high variance
    /// Dramatically different recommendations for day vs night to show clear mood impact
    static let timeOfDayAdjustments: [String: [TimeContext: [String]]] = [
        "social": [
            .day: ["cafe", "park", "fun", "shopping"],
            .night: ["restaurant", "fun", "art", "cafe"]
        ],
        "romantic": [
            .day: ["park", "art", "cafe", "wellness"],
            .night: ["restaurant", "art", "cafe", "park"]
        ],
        "energetic": [
            .day: ["gym", "park", "fun", "shopping"],
            .night: ["fun", "restaurant", "shopping", "art"]
        ],
        "adventurous": [
            .day: ["park", "gym", "fun", "art"],
            .night: ["fun", "restaurant", "art", "shopping"]
        ],
        "creative": [
            .day: ["art", "library", "park", "cafe"],
            .night: ["art", "cafe", "restaurant", "wellness"]
        ],
        "happy": [
            .day: ["park", "fun", "cafe", "shopping"],
            .night: ["restaurant", "fun", "shopping", "art"]
        ],
        "excited": [
            .day: ["fun", "park", "shopping", "gym"],
            .night: ["restaurant", "fun", "shopping", "art"]
        ],
        "relaxed": [
            .day: ["park", "wellness", "cafe", "library"],
            .night: ["wellness", "cafe", "restaurant", "art"]
        ],
        "calm": [
            .day: ["park", "library", "wellness", "cafe"],
            .night: ["wellness", "library", "cafe", "art"]
        ],
        "focused": [
            .day: ["library", "cafe", "park", "wellness"],
            .night: ["library", "wellness", "cafe", "art"]
        ]
    ]
    
    // MARK: - Recommendation Logic
    
    /// Gets recommended place categories for a given mood with Storyblok integration
    /// - Parameters:
    ///   - mood: The detected mood string
    ///   - timeContext: Day or night context (optional)
    /// - Returns: Array of recommended place categories in priority order
    static func getRecommendations(for mood: String, timeContext: TimeContext? = nil) async -> [String] {
        print("🎯 Getting recommendations for mood: \(mood)")
        
        // First try to get recommendations from Storyblok
        let storyblokCategories = await getStoryblokRecommendations(for: mood)
        
        if !storyblokCategories.isEmpty {
            print("✅ Using Storyblok recommendations: \(storyblokCategories)")
            return applyTimeContextAdjustments(categories: storyblokCategories, mood: mood, timeContext: timeContext)
        }
        
        // Fall back to local recommendations
        print("🔄 Using local recommendations for mood: \(mood)")
        return getLocalRecommendations(for: mood, timeContext: timeContext)
    }
    
    /// Gets recommended place categories for a given mood with time context (synchronous version)
    /// - Parameters:
    ///   - mood: The detected mood string
    ///   - timeContext: Day or night context (optional)
    /// - Returns: Array of recommended place categories in priority order
    static func getRecommendations(for mood: String, timeContext: TimeContext? = nil) -> [String] {
        return getLocalRecommendations(for: mood, timeContext: timeContext)
    }
    
    /// Gets recommendations from Storyblok CMS
    /// - Parameter mood: The detected mood string
    /// - Returns: Array of place categories from Storyblok
    private static func getStoryblokRecommendations(for mood: String) async -> [String] {
        let categoriesString = await StoryblokService.shared.fetchPlaceCategories(for: mood)
        
        // Parse comma-separated categories and clean them up
        let categories = categoriesString
            .components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
        
        return categories
    }
    
    /// Gets local recommendations with time context
    /// - Parameters:
    ///   - mood: The detected mood string
    ///   - timeContext: Day or night context (optional)
    /// - Returns: Array of recommended place categories
    private static func getLocalRecommendations(for mood: String, timeContext: TimeContext? = nil) -> [String] {
        // Check if we have time-specific adjustments for this mood
        if let timeContext = timeContext,
           let timeAdjustments = timeOfDayAdjustments[mood],
           let timeSpecificCategories = timeAdjustments[timeContext] {
            return timeSpecificCategories
        }
        
        // Fall back to primary mapping
        return moodToCategoryMapping[mood] ?? ["cafe", "park", "restaurant"]
    }
    
    /// Applies time context adjustments to Storyblok categories
    /// - Parameters:
    ///   - categories: Categories from Storyblok
    ///   - mood: The detected mood
    ///   - timeContext: Day or night context
    /// - Returns: Adjusted categories based on time context
    private static func applyTimeContextAdjustments(categories: [String], mood: String, timeContext: TimeContext?) -> [String] {
        guard let timeContext = timeContext else { return categories }
        
        var adjustedCategories = categories
        
        // Apply time-based filtering and reordering
        if timeContext == .night {
            // Prioritize evening-friendly venues
            let nightFriendly = ["restaurant", "fun", "cafe", "art"]
            adjustedCategories = adjustedCategories.sorted { category1, category2 in
                let priority1 = nightFriendly.firstIndex(of: category1) ?? nightFriendly.count
                let priority2 = nightFriendly.firstIndex(of: category2) ?? nightFriendly.count
                return priority1 < priority2
            }
        } else {
            // Prioritize day-friendly venues
            let dayFriendly = ["park", "gym", "wellness", "library", "shopping"]
            adjustedCategories = adjustedCategories.sorted { category1, category2 in
                let priority1 = dayFriendly.firstIndex(of: category1) ?? dayFriendly.count
                let priority2 = dayFriendly.firstIndex(of: category2) ?? dayFriendly.count
                return priority1 < priority2
            }
        }
        
        return adjustedCategories
    }
    
    /// Gets the primary (most recommended) category for a mood
    /// - Parameters:
    ///   - mood: The detected mood string
    ///   - timeContext: Day or night context (optional)
    /// - Returns: The top recommended place category
    static func getPrimaryRecommendation(for mood: String, timeContext: TimeContext? = nil) -> String {
        return getRecommendations(for: mood, timeContext: timeContext).first ?? "cafe"
    }
    
    /// Gets secondary recommendations (excluding primary) for a mood
    /// - Parameters:
    ///   - mood: The detected mood string
    ///   - timeContext: Day or night context (optional)
    /// - Returns: Array of secondary place categories
    static func getSecondaryRecommendations(for mood: String, timeContext: TimeContext? = nil) -> [String] {
        let allRecommendations = getRecommendations(for: mood, timeContext: timeContext)
        return Array(allRecommendations.dropFirst())
    }
    
    // MARK: - Advanced Scoring System
    
    /// Calculates a relevance score for a place category given a mood and context
    /// - Parameters:
    ///   - category: The place category to score
    ///   - mood: The detected mood
    ///   - timeContext: Day or night context (optional)
    ///   - userPreferences: Optional user preference weights
    /// - Returns: Relevance score from 0.0 to 1.0
    static func calculateRelevanceScore(
        for category: String,
        mood: String,
        timeContext: TimeContext? = nil,
        userPreferences: UserPreferences? = nil
    ) -> Double {
        let recommendations = getRecommendations(for: mood, timeContext: timeContext)
        
        guard let index = recommendations.firstIndex(of: category) else {
            return 0.0 // Category not recommended for this mood
        }
        
        // Base score decreases with position in recommendation list
        let baseScore = 1.0 - (Double(index) * 0.3)
        
        // Apply user preference multiplier if available
        let preferenceMultiplier = userPreferences?.getCategoryPreference(category) ?? 1.0
        
        // Apply time context bonus
        let timeBonus = getTimeContextBonus(category: category, mood: mood, timeContext: timeContext)
        
        return min(1.0, baseScore * preferenceMultiplier + timeBonus)
    }
    
    /// Calculates time context bonus for category-mood combinations
    private static func getTimeContextBonus(category: String, mood: String, timeContext: TimeContext?) -> Double {
        guard let timeContext = timeContext else { return 0.0 }
        
        // Night bonuses for social venues
        if timeContext == .night && ["restaurant", "fun"].contains(category) {
            return 0.1
        }
        
        // Day bonuses for outdoor and wellness activities
        if timeContext == .day && ["park", "gym", "wellness"].contains(category) {
            return 0.1
        }
        
        return 0.0
    }
    
    // MARK: - Utility Methods
    
    /// Gets all supported moods
    static var supportedMoods: [String] {
        return Array(moodToCategoryMapping.keys).sorted()
    }
    
    /// Gets all supported place categories
    static var supportedCategories: [String] {
        let allCategories = moodToCategoryMapping.values.flatMap { $0 }
        return Array(Set(allCategories)).sorted()
    }
    
    /// Validates if a mood is supported
    static func isMoodSupported(_ mood: String) -> Bool {
        return moodToCategoryMapping.keys.contains(mood)
    }
    
    /// Validates if a category is supported
    static func isCategorySupported(_ category: String) -> Bool {
        return supportedCategories.contains(category)
    }
}

// MARK: - Supporting Types

/// Time context for recommendations
enum TimeContext {
    case day    // 6 AM - 6 PM
    case night  // 6 PM - 6 AM
    
    /// Creates time context from current time
    static func current() -> TimeContext {
        let hour = Calendar.current.component(.hour, from: Date())
        return (hour >= 6 && hour < 18) ? .day : .night
    }
    
    /// Creates time context from specific hour (24-hour format)
    static func from(hour: Int) -> TimeContext {
        return (hour >= 6 && hour < 18) ? .day : .night
    }
}

/// User preferences for place categories
struct UserPreferences {
    private let categoryWeights: [String: Double]
    
    init(categoryWeights: [String: Double] = [:]) {
        self.categoryWeights = categoryWeights
    }
    
    /// Gets preference multiplier for a category (1.0 = neutral, >1.0 = preferred, <1.0 = less preferred)
    func getCategoryPreference(_ category: String) -> Double {
        return categoryWeights[category] ?? 1.0
    }
}

// MARK: - Integration Extensions

extension RecommendationEngine {
    
    /// Convenience method for integration with existing MoodAnalysisEngine
    /// - Parameter drawingPaths: Drawing paths from the canvas
    /// - Returns: Recommended place categories for the detected mood
    static func getRecommendationsFromDrawing(_ drawingPaths: [DrawingPath]) -> [String] {
        let detectedMood = MoodAnalysisEngine.detectMood(from: drawingPaths)
        let timeContext = TimeContext.current()
        return getRecommendations(for: detectedMood, timeContext: timeContext)
    }
    
    /// Gets primary recommendation from drawing analysis
    /// - Parameter drawingPaths: Drawing paths from the canvas
    /// - Returns: Top recommended place category
    static func getPrimaryRecommendationFromDrawing(_ drawingPaths: [DrawingPath]) -> String {
        let detectedMood = MoodAnalysisEngine.detectMood(from: drawingPaths)
        let timeContext = TimeContext.current()
        return getPrimaryRecommendation(for: detectedMood, timeContext: timeContext)
    }
}