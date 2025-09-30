import Foundation
import SwiftUI
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var drawingEntries: [DrawingEntry] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedEntry: DrawingEntry?
    
    // MARK: - Service References
    private let persistenceService = PersistenceService.shared
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupBindings()
        loadHistory()
    }
    
    // MARK: - Public Methods
    
    /// Loads all saved drawing entries from persistence service
    func loadHistory() {
        errorMessage = nil
        
        // Load entries from persistence service
        Task {
            await persistenceService.loadDrawingEntries()
            print("📚 Loading history with \(drawingEntries.count) entries")
        }
    }
    
    /// Refreshes the history by reloading from storage
    func refreshHistory() {
        loadHistory()
    }
    
    /// Deletes a specific drawing entry
    /// - Parameter entry: The DrawingEntry to delete
    func deleteEntry(_ entry: DrawingEntry) {
        print("🗑️ Attempting to delete entry: \(entry.id) - \(entry.detectedMood) from \(entry.formattedDate)")
        
        // First update persistence to ensure data consistency
        persistenceService.deleteDrawingEntry(entryId: entry.id)
        
        // Then update local array to match persistence
        drawingEntries.removeAll { $0.id == entry.id }
        
        print("🗑️ Successfully deleted entry. Remaining entries: \(drawingEntries.count)")
        
        // Force a complete reload to ensure UI consistency
        Task {
            await persistenceService.loadDrawingEntries()
        }
    }
    
    /// Clears all drawing entries
    func clearAllEntries() {
        persistenceService.clearAllEntries()
        print("🗑️ Cleared all history entries")
    }
    
    /// Selects an entry for detailed view
    /// - Parameter entry: The DrawingEntry to select
    func selectEntry(_ entry: DrawingEntry) {
        selectedEntry = entry
    }
    
    /// Deselects the currently selected entry
    func deselectEntry() {
        selectedEntry = nil
    }
    
    // MARK: - Computed Properties
    
    /// Returns entries grouped by date for sectioned display
    var entriesByDate: [Date: [DrawingEntry]] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: drawingEntries) { entry in
            calendar.startOfDay(for: entry.createdAt)
        }
        return grouped
    }
    
    /// Returns sorted dates for section headers
    var sortedDates: [Date] {
        return entriesByDate.keys.sorted(by: >)
    }
    
    /// Returns entries from today
    var todayEntries: [DrawingEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return drawingEntries.filter { calendar.startOfDay(for: $0.createdAt) == today }
    }
    
    /// Returns entries from this week (excluding today)
    var thisWeekEntries: [DrawingEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        
        return drawingEntries.filter { entry in
            let entryDate = calendar.startOfDay(for: entry.createdAt)
            return entryDate < today && entryDate >= weekAgo
        }
    }
    
    /// Returns entries older than a week
    var olderEntries: [DrawingEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        
        return drawingEntries.filter { entry in
            calendar.startOfDay(for: entry.createdAt) < weekAgo
        }
    }
    
    /// Returns mood statistics for analytics
    var moodStatistics: [String: Int] {
        let moodCounts = drawingEntries.reduce(into: [String: Int]()) { counts, entry in
            counts[entry.detectedMood, default: 0] += 1
        }
        return moodCounts
    }
    
    /// Returns the most frequent mood
    var mostFrequentMood: String? {
        return moodStatistics.max(by: { $0.value < $1.value })?.key
    }
    
    /// Returns total number of entries
    var totalEntries: Int {
        return drawingEntries.count
    }
    
    /// Returns whether there are any entries
    var hasEntries: Bool {
        return !drawingEntries.isEmpty
    }
    
    /// Returns entries for free users (limited to 3)
    var freeUserEntries: [DrawingEntry] {
        return Array(drawingEntries.prefix(3))
    }
    
    /// Returns whether there are more entries than the free limit
    var hasMoreThanFreeLimit: Bool {
        return drawingEntries.count > 3
    }
    
    /// Returns the number of hidden entries for free users
    var hiddenEntriesCount: Int {
        return max(0, drawingEntries.count - 3)
    }
    
    // MARK: - Private Methods
    
    private func setupBindings() {
        // Bind to persistence service's published entries
        persistenceService.$drawingEntries
            .receive(on: DispatchQueue.main)
            .assign(to: \.drawingEntries, on: self)
            .store(in: &cancellables)
        
        // Bind to persistence service's loading state
        persistenceService.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: \.isLoading, on: self)
            .store(in: &cancellables)
    }
    
    // MARK: - Helper Methods
    
    /// Formats a date for section headers
    /// - Parameter date: The date to format
    /// - Returns: Formatted string for display
    func formatDateForSection(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        
        if calendar.isDate(date, inSameDayAs: today) {
            return "Today"
        } else if calendar.isDate(date, inSameDayAs: yesterday) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
    
    /// Filters entries by mood
    /// - Parameter mood: The mood to filter by
    /// - Returns: Array of entries with the specified mood
    func entriesForMood(_ mood: String) -> [DrawingEntry] {
        return drawingEntries.filter { $0.detectedMood.lowercased() == mood.lowercased() }
    }
    
    /// Searches entries by mood or date
    /// - Parameter searchText: The text to search for
    /// - Returns: Array of matching entries
    func searchEntries(_ searchText: String) -> [DrawingEntry] {
        guard !searchText.isEmpty else { return drawingEntries }
        
        return drawingEntries.filter { entry in
            entry.detectedMood.localizedCaseInsensitiveContains(searchText) ||
            entry.formattedDate.localizedCaseInsensitiveContains(searchText) ||
            entry.recommendedPlaces.contains { place in
                place.name.localizedCaseInsensitiveContains(searchText) ||
                place.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// MARK: - Usage Examples
/*
 
 SwiftUI Integration:
 
 struct HistoryView: View {
     @StateObject private var viewModel = HistoryViewModel()
     
     var body: some View {
         NavigationView {
             List {
                 ForEach(viewModel.drawingEntries) { entry in
                     DrawingEntryRow(entry: entry)
                         .onTapGesture {
                             viewModel.selectEntry(entry)
                         }
                 }
                 .onDelete { indexSet in
                     for index in indexSet {
                         viewModel.deleteEntry(viewModel.drawingEntries[index])
                     }
                 }
             }
             .refreshable {
                 viewModel.refreshHistory()
             }
             .navigationTitle("History")
         }
         .onAppear {
             viewModel.loadHistory()
         }
     }
 }
 
 */