import Foundation

class StoryblokService {
    
    // MARK: - Configuration
    private let apiToken = Secrets.storyblokAccessToken
    private let baseURL = "https://api.storyblok.com/v2/cdn"
    
    // MARK: - Shared Instance
    static let shared = StoryblokService()
    
    private init() {
        print("🔧 StoryblokService initialized with token: \(String(apiToken.prefix(8)))...")
    }
    
    // MARK: - Public Methods
    
    /// Fetches place categories from Storyblok based on the detected mood
    /// - Parameter mood: The detected mood (e.g., "Calm", "Energetic", "Joyful")
    /// - Returns: Comma-separated string of place categories
    func fetchPlaceCategories(for mood: String) async -> String {
        print("📡 Fetching place categories for mood: \(mood)")
        
        do {
            let categories = try await performStoryblokRequest(for: mood)
            let result = categories.joined(separator: ", ")
            print("✅ Successfully fetched \(categories.count) categories from Storyblok: \(result)")
            return result
        } catch {
            print("❌ Error fetching from Storyblok: \(error.localizedDescription)")
            let fallback = getFallbackCategories(for: mood)
            print("🔄 Using fallback categories: \(fallback)")
            return fallback
        }
    }
    
    /// Fetches all available mood stories from Storyblok
    /// - Returns: Array of available mood slugs
    func fetchAvailableMoods() async -> [String] {
        print("📡 Fetching available moods from Storyblok")
        
        do {
            let moods = try await performMoodListRequest()
            print("✅ Successfully fetched \(moods.count) moods from Storyblok")
            return moods
        } catch {
            print("❌ Error fetching moods from Storyblok: \(error.localizedDescription)")
            return getDefaultMoods()
        }
    }
    
    /// Test method to verify Storyblok API connectivity
    /// - Returns: Boolean indicating if the API is accessible
    func testConnection() async -> Bool {
        print("🔧 Testing Storyblok API connection...")
        
        do {
            // Try to fetch a simple story to test connectivity
            let urlString = "\(baseURL)/stories?token=\(apiToken)&version=published&per_page=1"
            
            guard let url = URL(string: urlString) else {
                print("❌ Invalid test URL")
                return false
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setValue("MoodScape-iOS/1.0", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = 5.0
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                let isSuccess = httpResponse.statusCode == 200
                print(isSuccess ? "✅ Storyblok API connection successful" : "❌ Storyblok API returned status: \(httpResponse.statusCode)")
                return isSuccess
            }
            
            return false
        } catch {
            print("❌ Storyblok API connection failed: \(error.localizedDescription)")
            return false
        }
    }
    
    // MARK: - Private Methods
    
    private func performStoryblokRequest(for mood: String) async throws -> [String] {
        // Construct the Storyblok API URL for mood-specific categories
        let moodSlug = mood.lowercased().replacingOccurrences(of: " ", with: "-")
        let urlString = "\(baseURL)/stories/mood-categories/\(moodSlug)?token=\(apiToken)&version=published"
        
        print("🌐 Making request to: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            throw StoryblokError.invalidURL
        }
        
        // Create URL request with proper headers
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("MoodScape-iOS/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10.0
        
        // Perform the network request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check response status
        guard let httpResponse = response as? HTTPURLResponse else {
            throw StoryblokError.invalidResponse
        }
        
        print("📊 Storyblok response status: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode == 404 {
            // Story not found, try generic mood categories
            return try await performGenericMoodRequest(for: mood)
        }
        
        guard httpResponse.statusCode == 200 else {
            throw StoryblokError.networkError("HTTP \(httpResponse.statusCode)")
        }
        
        // Log response data for debugging
        if let responseString = String(data: data, encoding: .utf8) {
            print("📄 Storyblok response: \(responseString.prefix(200))...")
        }
        
        // Parse the JSON response
        do {
            let storyblokResponse = try JSONDecoder().decode(StoryblokResponse.self, from: data)
            return storyblokResponse.story.content.placeCategories
        } catch {
            print("❌ JSON decoding error: \(error)")
            throw StoryblokError.decodingError
        }
    }
    
    private func performGenericMoodRequest(for mood: String) async throws -> [String] {
        // Try to fetch from a generic mood-categories story
        let urlString = "\(baseURL)/stories/mood-categories?token=\(apiToken)&version=published"
        
        print("🌐 Trying generic mood categories: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            throw StoryblokError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("MoodScape-iOS/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw StoryblokError.invalidResponse
        }
        
        let storyblokResponse = try JSONDecoder().decode(StoryblokResponse.self, from: data)
        
        // Return categories based on mood from generic content
        return extractCategoriesForMood(mood, from: storyblokResponse.story.content)
    }
    
    private func performMoodListRequest() async throws -> [String] {
        // Fetch all stories in the mood-categories folder
        let urlString = "\(baseURL)/stories?starts_with=mood-categories/&token=\(apiToken)&version=published"
        
        print("🌐 Fetching mood list: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            throw StoryblokError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("MoodScape-iOS/1.0", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw StoryblokError.invalidResponse
        }
        
        let moodListResponse = try JSONDecoder().decode(StoryblokMoodListResponse.self, from: data)
        
        // Extract mood names from story slugs
        return moodListResponse.stories.compactMap { story in
            let slug = story.slug
            if slug.hasPrefix("mood-categories/") {
                let mood = String(slug.dropFirst("mood-categories/".count))
                return mood.replacingOccurrences(of: "-", with: " ").capitalized
            }
            return nil
        }
    }
    
    private func extractCategoriesForMood(_ mood: String, from content: StoryblokContent) -> [String] {
        // If the generic content has mood-specific mappings, use them
        // Otherwise, return the default place categories
        return content.placeCategories
    }
    
    private func getFallbackCategories(for mood: String) -> String {
        // Fallback categories when Storyblok is unavailable
        let fallbackMapping: [String: [String]] = [
            "calm": ["park", "library", "cafe", "garden", "bookstore"],
            "peaceful": ["park", "library", "meditation center", "garden", "quiet cafe"],
            "energetic": ["gym", "sports center", "dance studio", "hiking trail", "rock climbing"],
            "excited": ["amusement park", "concert venue", "sports bar", "arcade", "festival"],
            "joyful": ["restaurant", "shopping mall", "art gallery", "music venue", "social club"],
            "optimistic": ["cafe", "art studio", "community center", "farmers market", "workshop"],
            "melancholy": ["quiet cafe", "library", "art museum", "bookstore", "peaceful garden"],
            "contemplative": ["library", "art museum", "quiet park", "meditation center", "bookstore"],
            "passionate": ["art gallery", "music venue", "dance studio", "creative workshop", "theater"],
            "intense": ["gym", "sports center", "adventure park", "escape room", "martial arts"],
            "serious": ["library", "study hall", "quiet cafe", "business center", "coworking space"],
            "balanced": ["cafe", "park", "community center", "yoga studio", "wellness center"],
            "gentle": ["spa", "quiet cafe", "garden", "bookstore", "meditation center"],
            "busy": ["coworking space", "business district", "shopping center", "transit hub", "food court"],
            "happy": ["restaurant", "shopping center", "entertainment venue", "social club", "festival"],
            "sad": ["quiet cafe", "library", "park", "bookstore", "meditation center"],
            "angry": ["gym", "sports center", "boxing gym", "running track", "martial arts"],
            "stressed": ["spa", "yoga studio", "park", "meditation center", "wellness center"],
            "romantic": ["restaurant", "art gallery", "wine bar", "garden", "scenic viewpoint"],
            "adventurous": ["hiking trail", "adventure park", "rock climbing", "outdoor sports", "exploration site"],
            "creative": ["art studio", "craft workshop", "gallery", "maker space", "design center"],
            "social": ["restaurant", "bar", "community center", "social club", "event venue"],
            "relaxed": ["spa", "cafe", "park", "beach", "quiet lounge"],
            "focused": ["library", "coworking space", "study hall", "quiet cafe", "business center"]
        ]
        
        let categories = fallbackMapping[mood.lowercased()] ?? ["cafe", "park", "library"]
        return categories.joined(separator: ", ")
    }
    
    private func getDefaultMoods() -> [String] {
        return [
            "Happy", "Calm", "Energetic", "Creative", "Romantic", "Adventurous",
            "Serious", "Social", "Relaxed", "Focused", "Sad", "Angry",
            "Stressed", "Excited", "Peaceful", "Contemplative"
        ]
    }
}

// MARK: - Data Models

struct StoryblokResponse: Codable {
    let story: StoryblokStory
}

struct StoryblokStory: Codable {
    let content: StoryblokContent
    let slug: String
    let name: String
}

struct StoryblokContent: Codable {
    let placeCategories: [String]
    let moodDescription: String?
    let component: String?
    
    enum CodingKeys: String, CodingKey {
        case placeCategories = "place_categories"
        case moodDescription = "mood_description"
        case component
    }
}

struct StoryblokMoodListResponse: Codable {
    let stories: [StoryblokStoryItem]
}

struct StoryblokStoryItem: Codable {
    let slug: String
    let name: String
    let id: Int
}

// MARK: - Error Handling

enum StoryblokError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case networkError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Storyblok API URL"
        case .invalidResponse:
            return "Invalid response from Storyblok API"
        case .decodingError:
            return "Failed to decode Storyblok response"
        case .networkError(let message):
            return "Network error: \(message)"
        }
    }
}

// MARK: - Usage Example
/*
 
 Example Storyblok Content Structure:
 
 In your Storyblok space, create stories with slugs like:
 - mood-categories/calm
 - mood-categories/energetic
 - mood-categories/joyful
 
 Each story should have a content structure like:
 {
   "place_categories": ["park", "library", "quiet cafe", "garden", "bookstore"]
 }
 
 Usage in your app:
 
 let categories = await StoryblokService.shared.fetchPlaceCategories(for: "Calm")
 print(categories) // Output: "park, library, quiet cafe, garden, bookstore"
 
 */
