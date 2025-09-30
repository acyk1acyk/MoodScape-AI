import Foundation
import SwiftUI
import Combine
import CoreLocation

@MainActor
class SavedPlacesService: ObservableObject {
    
    // MARK: - Singleton
    static let shared = SavedPlacesService()
    
    // MARK: - Published Properties
    @Published var savedPlaces: [Place] = []
    @Published var isLoading: Bool = false
    
    // MARK: - Private Properties
    private let userDefaults = UserDefaults.standard
    private let savedPlacesKey = "SavedPlaces"
    
    // MARK: - Initialization
    private init() {
        loadSavedPlaces()
    }
    
    // MARK: - Public Methods
    
    /// Saves a place to the user's saved places
    /// - Parameter place: The Place to save
    func savePlace(_ place: Place) {
        guard !isPlaceSaved(place) else { return }
        
        savedPlaces.append(place)
        persistSavedPlaces()
        
        print("💾 Saved place: \(place.name)")
    }
    
    /// Removes a place from saved places
    /// - Parameter place: The Place to remove
    func removePlace(_ place: Place) {
        savedPlaces.removeAll { $0.id == place.id }
        persistSavedPlaces()
        
        print("🗑️ Removed saved place: \(place.name)")
    }
    
    /// Toggles the saved state of a place
    /// - Parameter place: The Place to toggle
    func togglePlace(_ place: Place) {
        if isPlaceSaved(place) {
            removePlace(place)
        } else {
            savePlace(place)
        }
    }
    
    /// Checks if a place is already saved
    /// - Parameter place: The Place to check
    /// - Returns: True if the place is saved
    func isPlaceSaved(_ place: Place) -> Bool {
        return savedPlaces.contains { $0.id == place.id }
    }
    
    /// Clears all saved places
    func clearAllSavedPlaces() {
        savedPlaces.removeAll()
        persistSavedPlaces()
        
        print("🗑️ Cleared all saved places")
    }
    
    /// Gets saved places by category
    /// - Parameter category: The category to filter by
    /// - Returns: Array of saved places in the category
    func getSavedPlaces(by category: String) -> [Place] {
        return savedPlaces.filter { $0.category.lowercased() == category.lowercased() }
    }
    
    /// Gets saved places sorted by distance from a location
    /// - Parameter userLocation: The user's current location
    /// - Returns: Array of saved places sorted by distance
    func getSavedPlacesByDistance(from userLocation: CLLocation) -> [Place] {
        return savedPlaces.sorted { place1, place2 in
            let distance1 = userLocation.distance(from: place1.location)
            let distance2 = userLocation.distance(from: place2.location)
            return distance1 < distance2
        }
    }
    
    // MARK: - Private Methods
    
    private func loadSavedPlaces() {
        guard let data = userDefaults.data(forKey: savedPlacesKey) else {
            savedPlaces = []
            return
        }
        
        do {
            let decoder = JSONDecoder()
            savedPlaces = try decoder.decode([Place].self, from: data)
            print("📱 Loaded \(savedPlaces.count) saved places")
        } catch {
            print("❌ Failed to load saved places: \(error)")
            savedPlaces = []
        }
    }
    
    private func persistSavedPlaces() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(savedPlaces)
            userDefaults.set(data, forKey: savedPlacesKey)
            print("💾 Persisted \(savedPlaces.count) saved places")
        } catch {
            print("❌ Failed to persist saved places: \(error)")
        }
    }
}

