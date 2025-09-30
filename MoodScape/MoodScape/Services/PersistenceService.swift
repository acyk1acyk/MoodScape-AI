import Foundation
import SwiftUI
import Combine
import CoreLocation

class PersistenceService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var drawingEntries: [DrawingEntry] = []
    @Published var isLoading: Bool = false
    
    // MARK: - Configuration
    private let userDefaults = UserDefaults.standard
    private let entriesKey = "MoodScape_DrawingEntries"
    private let maxEntries = 100 // Limit entries to prevent storage bloat
    
    // MARK: - File-based storage paths
    private let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    private var entriesFileURL: URL {
        return documentsDirectory.appendingPathComponent("drawing_entries.json")
    }
    
    // MARK: - Shared Instance
    static let shared = PersistenceService()
    
    // MARK: - Initialization
    private init() {
        loadDrawingEntries()
    }
    
    // MARK: - Public Methods
    
    /// Saves a new drawing entry with mood analysis and place recommendations
    /// 
    /// ⚠️ IMPORTANT: This method should only be called with complete data after successful
    /// place recommendations have been fetched. Incomplete entries should not be saved.
    /// 
    /// - Parameters:
    ///   - drawingPaths: Array of drawing paths from the canvas (must not be empty)
    ///   - detectedMood: Mood detected by MoodAnalysisEngine (must not be empty)
    ///   - recommendedPlaces: Places recommended based on mood (must not be empty)
    ///   - userLocation: User's location when drawing was created (optional)
    func saveDrawingEntry(
        drawingPaths: [DrawingPath],
        detectedMood: String,
        recommendedPlaces: [Place],
        userLocation: CLLocation? = nil
    ) {
        let entry = DrawingEntry(
            id: UUID(),
            drawingPaths: drawingPaths,
            detectedMood: detectedMood,
            recommendedPlaces: recommendedPlaces,
            createdAt: Date(),
            location: userLocation != nil ? CodableCoordinate(coordinate: userLocation!.coordinate) : nil
        )
        
        // Add to beginning of array (most recent first)
        drawingEntries.insert(entry, at: 0)
        
        // Limit the number of stored entries
        if drawingEntries.count > maxEntries {
            drawingEntries = Array(drawingEntries.prefix(maxEntries))
        }
        
        // Save to persistent storage
        saveToStorage()
        
        print("✅ Saved drawing entry: \(entry.detectedMood) mood with \(entry.recommendedPlaces.count) places")
    }
    
    /// Loads all saved drawing entries from storage (async version)
    @MainActor
    func loadDrawingEntries() async {
        isLoading = true
        
        // Perform loading on background queue to avoid blocking UI
        let loadedEntries = await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // Try file-based storage first, fallback to UserDefaults
                if let entries = self.loadFromFileStorage() {
                    continuation.resume(returning: entries)
                } else if let entries = self.loadFromUserDefaults() {
                    // Migrate to file storage
                    self.saveToFileStorage()
                    continuation.resume(returning: entries)
                } else {
                    continuation.resume(returning: [])
                }
            }
        }
        
        drawingEntries = loadedEntries
        isLoading = false
        print("📱 Loaded \(drawingEntries.count) drawing entries")
    }
    
    /// Loads all saved drawing entries from storage (synchronous version for compatibility)
    func loadDrawingEntries() {
        isLoading = true
        
        // Try file-based storage first, fallback to UserDefaults
        if let entries = loadFromFileStorage() {
            drawingEntries = entries
        } else if let entries = loadFromUserDefaults() {
            drawingEntries = entries
            // Migrate to file storage
            saveToFileStorage()
        } else {
            drawingEntries = []
        }
        
        isLoading = false
        print("📱 Loaded \(drawingEntries.count) drawing entries")
    }
    
    /// Deletes a specific drawing entry
    /// - Parameter entryId: UUID of the entry to delete
    func deleteDrawingEntry(entryId: UUID) {
        let initialCount = drawingEntries.count
        drawingEntries.removeAll { $0.id == entryId }
        let finalCount = drawingEntries.count
        
        if initialCount != finalCount {
            saveToStorage()
            print("🗑️ Successfully deleted drawing entry: \(entryId). Entries: \(initialCount) → \(finalCount)")
        } else {
            print("⚠️ Entry with ID \(entryId) not found for deletion")
        }
    }
    
    /// Deletes all drawing entries
    func clearAllEntries() {
        drawingEntries.removeAll()
        saveToStorage()
        
        // Also clear UserDefaults
        userDefaults.removeObject(forKey: entriesKey)
        
        print("🧹 Cleared all drawing entries")
    }
    
    /// Gets entries filtered by mood
    /// - Parameter mood: Mood to filter by
    /// - Returns: Array of entries matching the mood
    func getEntries(for mood: String) -> [DrawingEntry] {
        return drawingEntries.filter { $0.detectedMood.lowercased() == mood.lowercased() }
    }
    
    /// Gets entries from a specific date range
    /// - Parameters:
    ///   - startDate: Start date for filtering
    ///   - endDate: End date for filtering
    /// - Returns: Array of entries within the date range
    func getEntries(from startDate: Date, to endDate: Date) -> [DrawingEntry] {
        return drawingEntries.filter { entry in
            entry.createdAt >= startDate && entry.createdAt <= endDate
        }
    }
    
    /// Gets mood statistics for analytics
    /// - Returns: Dictionary with mood counts
    func getMoodStatistics() -> [String: Int] {
        var moodCounts: [String: Int] = [:]
        
        for entry in drawingEntries {
            moodCounts[entry.detectedMood, default: 0] += 1
        }
        
        return moodCounts
    }
    
    /// Exports drawing entries as JSON data
    /// - Returns: JSON data of all entries
    func exportData() -> Data? {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            return try encoder.encode(drawingEntries)
        } catch {
            print("❌ Failed to export data: \(error)")
            return nil
        }
    }
    
    /// Imports drawing entries from JSON data
    /// - Parameter data: JSON data to import
    /// - Returns: Success status
    func importData(_ data: Data) -> Bool {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let importedEntries = try decoder.decode([DrawingEntry].self, from: data)
            
            // Merge with existing entries, avoiding duplicates
            let existingIds = Set(drawingEntries.map { $0.id })
            let newEntries = importedEntries.filter { !existingIds.contains($0.id) }
            
            drawingEntries.append(contentsOf: newEntries)
            drawingEntries.sort { $0.createdAt > $1.createdAt } // Sort by date, newest first
            
            saveToStorage()
            print("📥 Imported \(newEntries.count) new entries")
            return true
        } catch {
            print("❌ Failed to import data: \(error)")
            return false
        }
    }
    
    // MARK: - Private Methods
    
    private func saveToStorage() {
        // Use file-based storage for better performance with larger datasets
        saveToFileStorage()
        
        // Keep a backup in UserDefaults for smaller datasets
        if drawingEntries.count <= 10 {
            saveToUserDefaults()
        }
    }
    
    private func saveToFileStorage() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(drawingEntries)
            try data.write(to: entriesFileURL)
        } catch {
            print("❌ Failed to save to file storage: \(error)")
            // Fallback to UserDefaults
            saveToUserDefaults()
        }
    }
    
    private func saveToUserDefaults() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(drawingEntries)
            userDefaults.set(data, forKey: entriesKey)
        } catch {
            print("❌ Failed to save to UserDefaults: \(error)")
        }
    }
    
    private func loadFromFileStorage() -> [DrawingEntry]? {
        do {
            let data = try Data(contentsOf: entriesFileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([DrawingEntry].self, from: data)
        } catch {
            print("⚠️ Failed to load from file storage: \(error)")
            return nil
        }
    }
    
    private func loadFromUserDefaults() -> [DrawingEntry]? {
        guard let data = userDefaults.data(forKey: entriesKey) else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([DrawingEntry].self, from: data)
        } catch {
            print("⚠️ Failed to load from UserDefaults: \(error)")
            return nil
        }
    }
}

// MARK: - Drawing Entry Model

struct DrawingEntry: Codable, Identifiable, Hashable {
    let id: UUID
    let drawingPaths: [DrawingPath]
    let detectedMood: String
    let recommendedPlaces: [Place]
    let createdAt: Date
    let location: CodableCoordinate?
    
    // MARK: - Computed Properties
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt)
    }
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
    
    var moodIcon: String {
        switch detectedMood.lowercased() {
        case "calm", "peaceful": return "leaf.fill"
        case "energetic", "excited": return "bolt.fill"
        case "joyful", "optimistic": return "sun.max.fill"
        case "melancholy", "melancholic", "sad": return "cloud.drizzle.fill"
        case "passionate": return "flame.fill"
        case "intense", "serious": return "exclamationmark.triangle.fill"
        case "contemplative": return "brain.head.profile"
        case "balanced", "gentle": return "heart.fill"
        case "busy": return "timer.circle.fill"
        case "creative": return "paintbrush.pointed.fill"
        case "anxious", "worried": return "wind"
        case "tired", "exhausted": return "moon.zzz.fill"
        case "angry", "frustrated": return "bolt.horizontal.fill"
        default: return "face.dashed.fill"
        }
    }
    
    var primaryPlace: Place? {
        return recommendedPlaces.first
    }
    
    var hasLocation: Bool {
        return location != nil
    }
    
    var coordinate: CLLocationCoordinate2D? {
        return location?.coordinate
    }
    
    // MARK: - Methods
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: DrawingEntry, rhs: DrawingEntry) -> Bool {
        return lhs.id == rhs.id
    }
}

// MARK: - Codable Coordinate Helper

struct CodableCoordinate: Codable {
    let latitude: Double
    let longitude: Double
    
    init(coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
    
    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - Usage Examples
/*
 
 Saving a drawing entry:
 
 // After mood analysis and place recommendations
 PersistenceService.shared.saveDrawingEntry(
     drawingPaths: canvasDrawingPaths,
     detectedMood: "Calm",
     recommendedPlaces: nearbyPlaces,
     userLocation: currentLocation
 )
 
 Loading entries for HistoryView:
 
 @StateObject private var persistenceService = PersistenceService.shared
 
 var body: some View {
     List(persistenceService.drawingEntries) { entry in
         HistoryEntryRow(entry: entry)
     }
     .onAppear {
         persistenceService.loadDrawingEntries()
     }
 }
 
 Filtering entries:
 
 // Get all "Calm" mood entries
 let calmEntries = PersistenceService.shared.getEntries(for: "Calm")
 
 // Get entries from last week
 let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
 let recentEntries = PersistenceService.shared.getEntries(from: lastWeek, to: Date())
 
 Analytics:
 
 let moodStats = PersistenceService.shared.getMoodStatistics()
 // Returns: ["Calm": 15, "Energetic": 8, "Joyful": 12, ...]
 
 */