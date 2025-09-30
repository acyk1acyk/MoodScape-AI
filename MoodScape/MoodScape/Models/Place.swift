import Foundation
import CoreLocation

// MARK: - Place Model

struct Place: Codable, Hashable, Identifiable {
    let id: String
    let name: String
    let category: String
    let address: String
    let latitude: Double
    let longitude: Double
    let rating: Double
    let priceLevel: Int?
    let photoReference: String?
    let imageURL: String?
    let isOpen: Bool?
    let distance: Double?
    let reviews: [PlaceReview]?
    
    init(id: String, name: String, category: String, address: String, 
         latitude: Double, longitude: Double, rating: Double, 
         priceLevel: Int? = nil, photoReference: String? = nil, 
         imageURL: String? = nil, isOpen: Bool? = nil, distance: Double? = nil, reviews: [PlaceReview]? = nil) {
        self.id = id
        self.name = name
        self.category = category
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.rating = rating
        self.priceLevel = priceLevel
        self.photoReference = photoReference
        self.imageURL = imageURL
        self.isOpen = isOpen
        self.distance = distance
        self.reviews = reviews
    }
    
    var location: CLLocation {
        return CLLocation(latitude: latitude, longitude: longitude)
    }
    
    var priceDescription: String {
        guard let priceLevel = priceLevel else { return "Price not available" }
        return String(repeating: "$", count: max(1, min(priceLevel, 4)))
    }
    
    var statusDescription: String {
        guard let isOpen = isOpen else { return "Hours unknown" }
        return isOpen ? "Open now" : "Closed"
    }
}

// MARK: - Place Review Model

struct PlaceReview: Codable, Hashable {
    let authorName: String
    let rating: Int
    let text: String
    let time: Date
}