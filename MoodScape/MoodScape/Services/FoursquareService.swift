import Foundation
import CoreLocation

class FoursquareService {
    
    // MARK: - Configuration
    private let apiKey = Secrets.foursquareApiKey
    private let baseURL = "https://api.foursquare.com/v3/places"
    private let radius = 5000 // Search radius in meters (5km)
    
    // MARK: - Shared Instance
    static let shared = FoursquareService()
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// Fetches nearby places based on categories and user location
    /// - Parameters:
    ///   - categories: Comma-separated string of place categories from StoryblokService
    ///   - location: User's current location from LocationService
    /// - Returns: Array of Place objects
    func fetchNearbyPlaces(for categories: String, at location: CLLocation) async -> [Place] {
        print("🔍 Foursquare: Starting search for categories: \(categories)")
        print("📍 Foursquare: Location: \(location.coordinate.latitude), \(location.coordinate.longitude)")
        print("🔑 Foursquare: API Key: \(String(apiKey.prefix(10)))...\(String(apiKey.suffix(4)))")
        
        // Check if we have a valid API key
        if apiKey == "YOUR_FOURSQUARE_API_KEY" || apiKey.isEmpty {
            print("⚠️ Foursquare: Invalid API key, using mock data")
            return generateMockPlaces(for: categories, at: location)
        }
        
        // Test API key with a simple request first
        let testResult = await testAPIConnection(location: location)
        if !testResult {
            print("❌ Foursquare: API connection test failed, using mock data")
            return generateMockPlaces(for: categories, at: location)
        }
        
        do {
            let startTime = Date()
            let places = try await performPlacesSearch(categories: categories, location: location)
            let duration = Date().timeIntervalSince(startTime)
            print("✅ Foursquare: Found \(places.count) real places in \(String(format: "%.2f", duration))s")
            
            // If no real places found, use mock data as fallback
            if places.isEmpty {
                print("⚠️ Foursquare: No real places found, using mock data")
                return generateMockPlaces(for: categories, at: location)
            }
            
            return places
        } catch {
            print("❌ Foursquare: API Error - \(error.localizedDescription)")
            if let foursquareError = error as? FoursquareError {
                print("❌ Foursquare: Specific error - \(foursquareError)")
            }
            print("🔄 Foursquare: Falling back to mock data")
            return generateMockPlaces(for: categories, at: location)
        }
    }
    
    /// Fetches place details including photos and additional information
    /// - Parameter placeId: Foursquare place fsq_id
    /// - Returns: Detailed Place object
    func fetchPlaceDetails(placeId: String) async -> Place? {
        do {
            let place = try await performPlaceDetailsRequest(placeId: placeId)
            return place
        } catch {
            print("Error fetching place details: \(error)")
            return nil
        }
    }
    
    // MARK: - Private Methods
    
    /// Tests API connection with a simple request
    private func testAPIConnection(location: CLLocation) async -> Bool {
        print("🧪 Foursquare: Testing API connection...")
        
        let testURL = "\(baseURL)/search?" +
                     "ll=\(location.coordinate.latitude),\(location.coordinate.longitude)" +
                     "&radius=1000" +
                     "&limit=1"
        
        guard let url = URL(string: testURL) else {
            print("❌ Foursquare: Invalid test URL")
            return false
        }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Foursquare: Invalid HTTP response in test")
                return false
            }
            
            print("🧪 Foursquare: Test API HTTP Status: \(httpResponse.statusCode)")
            
            if httpResponse.statusCode == 200 {
                // Try to parse the response
                if let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let results = jsonObject["results"] as? [[String: Any]] {
                    print("✅ Foursquare: API connection test successful")
                    return true
                } else {
                    print("❌ Foursquare: Could not parse test response")
                    return false
                }
            } else {
                let responseString = String(data: data, encoding: .utf8) ?? "No response body"
                print("❌ Foursquare: Test API HTTP Error \(httpResponse.statusCode): \(responseString)")
                
                // Provide specific error guidance
                switch httpResponse.statusCode {
                case 401:
                    print("💡 Foursquare: 401 Unauthorized - Check your API key format and validity")
                case 403:
                    print("💡 Foursquare: 403 Forbidden - API key may not have Places API access")
                case 429:
                    print("💡 Foursquare: 429 Rate Limited - Too many requests, try again later")
                case 500...599:
                    print("💡 Foursquare: Server error - Foursquare API may be temporarily unavailable")
                default:
                    print("💡 Foursquare: Unexpected error - Check API documentation")
                }
                
                return false
            }
        } catch {
            print("❌ Foursquare: Test API request failed: \(error)")
            return false
        }
    }
    
    /// Generates mock places for development/testing when API key is not available
    private func generateMockPlaces(for categories: String, at location: CLLocation) -> [Place] {
        let categoryArray = categories.components(separatedBy: ", ")
        var mockPlaces: [Place] = []
        
        // Mock places based on categories
        for (index, category) in categoryArray.enumerated() {
            let places = getMockPlacesForCategory(category.trimmingCharacters(in: .whitespaces), baseLocation: location, offset: index)
            mockPlaces.append(contentsOf: places)
        }
        
        return Array(mockPlaces.prefix(8)) // Return up to 8 places
    }
    
    private func getMockPlacesForCategory(_ category: String, baseLocation: CLLocation, offset: Int) -> [Place] {
        let mockData: [String: [(name: String, rating: Double, address: String)]] = [
            "library": [
                ("Central Library", 4.5, "123 Main St"),
                ("University Library", 4.7, "456 College Ave"),
                ("Quiet Study Hall", 4.3, "789 Academic Blvd")
            ],
            "cafe": [
                ("Peaceful Grounds Coffee", 4.6, "321 Calm St"),
                ("Study Cafe", 4.4, "654 Focus Ave"),
                ("Quiet Corner Cafe", 4.5, "987 Serene Rd")
            ],
            "quiet cafe": [
                ("Silent Sip Cafe", 4.8, "111 Whisper Lane"),
                ("Tranquil Tea House", 4.6, "222 Peaceful Pl"),
                ("Mindful Moments Cafe", 4.7, "333 Zen Way")
            ],
            "study hall": [
                ("Focus Study Center", 4.5, "444 Academic Ave"),
                ("Quiet Learning Space", 4.6, "555 Scholar St"),
                ("Concentration Hall", 4.4, "666 Study Blvd")
            ],
            "park": [
                ("Meditation Park", 4.4, "555 Nature Trail"),
                ("Quiet Gardens", 4.6, "666 Serenity Path"),
                ("Contemplation Grove", 4.5, "777 Reflection Rd")
            ],
            "gym": [
                ("Focus Fitness", 4.3, "888 Energy St"),
                ("Mindful Movement", 4.5, "999 Strength Ave"),
                ("Zen Fitness Center", 4.4, "101 Balance Blvd")
            ]
        ]
        
        let placesForCategory = mockData[category.lowercased()] ?? mockData["cafe"] ?? []
        
        return placesForCategory.enumerated().map { (index, placeData) in
            // Generate slightly different coordinates around the base location
            let latOffset = Double.random(in: -0.01...0.01) + (Double(offset + index) * 0.002)
            let lngOffset = Double.random(in: -0.01...0.01) + (Double(offset + index) * 0.002)
            
            return Place(
                id: "mock_\(category)_\(index)_\(offset)",
                name: placeData.name,
                category: category,
                address: placeData.address,
                latitude: baseLocation.coordinate.latitude + latOffset,
                longitude: baseLocation.coordinate.longitude + lngOffset,
                rating: placeData.rating,
                priceLevel: Int.random(in: 1...3),
                photoReference: nil,
                isOpen: Bool.random(),
                distance: Double.random(in: 0.5...3.0) * 1000 // Distance in meters
            )
        }
    }
    
    private func performPlacesSearch(categories: String, location: CLLocation) async throws -> [Place] {
        let categoryArray = categories.components(separatedBy: ", ")
        var allPlaces: [Place] = []
        
        print("🔍 Foursquare: Searching \(categoryArray.count) categories: \(categoryArray)")
        
        // Search for each category to get diverse results
        // Limit to 2 categories for faster response and to avoid API limits
        for (index, category) in categoryArray.prefix(2).enumerated() {
            let cleanCategory = category.trimmingCharacters(in: .whitespaces)
            print("🔍 Foursquare: Searching category \(index + 1): '\(cleanCategory)'")
            
            do {
                let places = try await searchPlacesForCategory(cleanCategory, location: location)
                print("✅ Foursquare: Found \(places.count) places for '\(cleanCategory)'")
                allPlaces.append(contentsOf: places)
            } catch {
                print("⚠️ Foursquare: Failed to search '\(cleanCategory)': \(error)")
                // Continue with other categories even if one fails
            }
        }
        
        // Remove duplicates and sort by rating
        let uniquePlaces = Array(Set(allPlaces)).sorted { $0.rating > $1.rating }
        
        print("📊 Foursquare: Total unique places found: \(uniquePlaces.count)")
        
        // Return top 8 places for better performance
        return Array(uniquePlaces.prefix(8))
    }
    
    private func searchPlacesForCategory(_ category: String, location: CLLocation) async throws -> [Place] {
        let foursquareCategories = mapCategoryToFoursquareCategories(category)
        print("🔍 Foursquare: Mapping '\(category)' → '\(foursquareCategories)'")
        
        // Construct the Foursquare Places Search URL
        var urlComponents = URLComponents(string: "\(baseURL)/search")!
        urlComponents.queryItems = [
            URLQueryItem(name: "ll", value: "\(location.coordinate.latitude),\(location.coordinate.longitude)"),
            URLQueryItem(name: "radius", value: "\(radius)"),
            URLQueryItem(name: "categories", value: foursquareCategories),
            URLQueryItem(name: "limit", value: "20"),
            URLQueryItem(name: "fields", value: "fsq_id,name,location,rating,price,photos,hours,distance")
        ]
        
        guard let url = urlComponents.url else {
            print("❌ Foursquare: Invalid URL constructed")
            throw FoursquareError.invalidURL
        }
        
        print("🌐 Foursquare: API URL: \(url.absoluteString)")
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let startTime = Date()
        let (data, response) = try await URLSession.shared.data(for: request)
        let requestDuration = Date().timeIntervalSince(startTime)
        print("⏱️ Foursquare: API request took \(String(format: "%.2f", requestDuration))s")
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ Foursquare: Invalid HTTP response")
            throw FoursquareError.invalidResponse
        }
        
        print("📡 Foursquare: HTTP Status: \(httpResponse.statusCode)")
        
        if httpResponse.statusCode != 200 {
            let responseString = String(data: data, encoding: .utf8) ?? "No response body"
            print("❌ Foursquare: HTTP Error \(httpResponse.statusCode): \(responseString)")
            throw FoursquareError.invalidResponse
        }
        
        do {
            let placesResponse = try JSONDecoder().decode(FoursquareResponse.self, from: data)
            print("✅ Foursquare: Successfully parsed \(placesResponse.results.count) results")
            
            return placesResponse.results.map { foursquarePlace in
                Place(
                    id: foursquarePlace.fsqId,
                    name: foursquarePlace.name,
                    category: category,
                    address: foursquarePlace.location.formattedAddress,
                    latitude: foursquarePlace.location.latitude,
                    longitude: foursquarePlace.location.longitude,
                    rating: foursquarePlace.rating ?? 0.0,
                    priceLevel: foursquarePlace.price,
                    photoReference: foursquarePlace.photos?.first?.prefix,
                    isOpen: foursquarePlace.hours?.isOpen,
                    distance: foursquarePlace.distance
                )
            }
        } catch {
            let responseString = String(data: data, encoding: .utf8) ?? "No response body"
            print("❌ Foursquare: JSON Decode Error: \(error)")
            print("❌ Foursquare: Response Data: \(responseString)")
            throw error
        }
    }
    
    private func performPlaceDetailsRequest(placeId: String) async throws -> Place {
        let urlString = "\(baseURL)/\(placeId)?fields=fsq_id,name,location,rating,price,photos,hours,description,website,tel"
        
        guard let url = URL(string: urlString) else {
            throw FoursquareError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw FoursquareError.invalidResponse
        }
        
        let foursquarePlace = try JSONDecoder().decode(FoursquarePlace.self, from: data)
        
        return Place(
            id: foursquarePlace.fsqId,
            name: foursquarePlace.name,
            category: "detailed",
            address: foursquarePlace.location.formattedAddress,
            latitude: foursquarePlace.location.latitude,
            longitude: foursquarePlace.location.longitude,
            rating: foursquarePlace.rating ?? 0.0,
            priceLevel: foursquarePlace.price,
            photoReference: foursquarePlace.photos?.first?.prefix,
            isOpen: foursquarePlace.hours?.isOpen,
            distance: foursquarePlace.distance
        )
    }
    
    private func mapCategoryToFoursquareCategories(_ category: String) -> String {
        let categoryMapping: [String: String] = [
            // Food & Drink
            "cafe": "13065", // Coffee Shop
            "coffee": "13065", // Coffee Shop
            "restaurant": "13065,13003", // Coffee Shop, Restaurant
            "bar": "13003", // Bar
            "quiet cafe": "13065", // Coffee Shop
            
            // Recreation & Fitness
            "park": "16032", // Park
            "gym": "18021", // Gym / Fitness Center
            "sports center": "18021", // Gym / Fitness Center
            "yoga studio": "18070", // Yoga Studio
            "dance studio": "18070", // Dance Studio
            "spa": "18047", // Spa
            "hiking trail": "16032", // Park
            "garden": "16032", // Park
            
            // Culture & Learning
            "library": "12058", // Library
            "museum": "12026", // Museum
            "art gallery": "12020", // Art Gallery
            "bookstore": "17024", // Bookstore
            "study hall": "12058", // Library
            "art studio": "12020", // Art Gallery
            "community center": "12000", // Arts and Entertainment
            
            // Entertainment
            "theater": "12062", // Theater
            "music venue": "10032", // Music Venue
            "amusement park": "10018", // Amusement Park
            "arcade": "10018", // Amusement Park
            "cinema": "10019", // Movie Theater
            
            // Shopping & Services
            "shopping mall": "17000", // Retail
            "coworking space": "19014", // Coworking Space
            "business district": "19000", // Professional and Other Places
            
            // Wellness & Spiritual
            "meditation center": "12054", // Spiritual Center
            "place of worship": "12054", // Spiritual Center
            
            // Accommodation & Travel
            "hotel": "19014", // Hotel
            "adventure park": "10018" // Amusement Park
        ]
        
        let mappedCategories = categoryMapping[category.lowercased()] ?? "13065" // Default to Coffee Shop
        print("🗺️ Foursquare: Mapped '\(category)' → '\(mappedCategories)'")
        return mappedCategories
    }
    
    /// Generates photo URL from photo prefix
    func getPhotoURL(photoPrefix: String, size: String = "300x300") -> URL? {
        let urlString = "\(photoPrefix)\(size)"
        return URL(string: urlString)
    }
    
    /// Debug method to test API key validity
    func testAPIKey() async {
        print("🔑 Foursquare: Testing API key validity...")
        print("🔑 Foursquare: Key format: \(String(apiKey.prefix(10)))...\(String(apiKey.suffix(4)))")
        print("🔑 Foursquare: Key length: \(apiKey.count) characters")
        
        // Test with a simple location (San Francisco)
        let testLocation = CLLocation(latitude: 37.7749, longitude: -122.4194)
        let success = await testAPIConnection(location: testLocation)
        
        if success {
            print("✅ Foursquare: API key is working correctly")
        } else {
            print("❌ Foursquare: API key test failed - check your Foursquare Developer Console settings")
            print("💡 Foursquare: Make sure Places API is enabled and you have sufficient quota")
        }
    }
    
    /// Enhanced debug method with detailed API testing
    func debugAPICall() async {
        print("🔍 Foursquare: Starting enhanced debug test...")
        
        let testLocation = CLLocation(latitude: 37.7749, longitude: -122.4194)
        let testURL = "\(baseURL)/search?ll=\(testLocation.coordinate.latitude),\(testLocation.coordinate.longitude)&radius=1000&limit=1"
        
        print("🌐 Debug URL: \(testURL)")
        print("🔑 Debug API Key: \(apiKey)")
        
        guard let url = URL(string: testURL) else {
            print("❌ Debug: Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        print("📋 Debug Headers:")
        print("   Authorization: \(apiKey)")
        print("   Accept: application/json")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📡 Debug HTTP Status: \(httpResponse.statusCode)")
                print("📋 Debug Response Headers: \(httpResponse.allHeaderFields)")
            }
            
            let responseString = String(data: data, encoding: .utf8) ?? "No response body"
            print("📄 Debug Response Body: \(responseString)")
            
        } catch {
            print("❌ Debug Network Error: \(error)")
        }
    }
}

// MARK: - Foursquare API Response Models

private struct FoursquareResponse: Codable {
    let results: [FoursquarePlace]
}

private struct FoursquarePlace: Codable {
    let fsqId: String
    let name: String
    let location: FoursquareLocation
    let rating: Double?
    let price: Int?
    let photos: [FoursquarePhoto]?
    let hours: FoursquareHours?
    let distance: Double?
    
    enum CodingKeys: String, CodingKey {
        case fsqId = "fsq_id"
        case name, location, rating, price, photos, hours, distance
    }
}

private struct FoursquareLocation: Codable {
    let latitude: Double
    let longitude: Double
    let formattedAddress: String
    
    enum CodingKeys: String, CodingKey {
        case latitude = "lat"
        case longitude = "lng"
        case formattedAddress = "formatted_address"
    }
}

private struct FoursquarePhoto: Codable {
    let prefix: String
    let suffix: String
}

private struct FoursquareHours: Codable {
    let isOpen: Bool?
    
    enum CodingKeys: String, CodingKey {
        case isOpen = "open_now"
    }
}

// MARK: - Error Handling

enum FoursquareError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(String)
    case decodingError
    case noResults
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Foursquare API URL"
        case .invalidResponse:
            return "Invalid response from Foursquare API"
        case .apiError(let status):
            return "Foursquare API error: \(status)"
        case .decodingError:
            return "Failed to decode Foursquare response"
        case .noResults:
            return "No places found for the given criteria"
        }
    }
}

// MARK: - Usage Examples
/*
 
 Integration with MoodScape services:
 
 // Get mood-based place recommendations
 let detectedMood = "Calm"
 let categories = await StoryblokService.shared.fetchPlaceCategories(for: detectedMood)
 let userLocation = try await LocationService.shared.getCurrentLocation()
 let places = await FoursquareService.shared.fetchNearbyPlaces(for: categories, at: userLocation)
 
 // Display places in UI
 for place in places {
     print("\(place.name) - \(place.rating)⭐ - \(place.priceDescription)")
     
     // Get place photo if available
     if let photoPrefix = place.photoReference {
         let photoURL = FoursquareService.shared.getPhotoURL(photoPrefix: photoPrefix)
         // Load and display image
     }
 }
 
 // Get detailed information for a specific place
 if let detailedPlace = await FoursquareService.shared.fetchPlaceDetails(placeId: places.first?.id ?? "") {
     print("Detailed place: \(detailedPlace.name)")
 }
 
 */