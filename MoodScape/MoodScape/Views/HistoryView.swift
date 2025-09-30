import SwiftUI

enum DateRange: String, CaseIterable {
    case all = "All Time"
    case today = "Today"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
}

enum SortOption: String, CaseIterable {
    case newestFirst = "Newest First"
    case oldestFirst = "Oldest First"
    case byMood = "By Mood"
}

struct HistoryView: View {
    @EnvironmentObject private var revenueCatService: RevenueCatService
    @StateObject private var viewModel = HistoryViewModel()
    @State private var selectedDate = Date()
    @State private var selectedDay: Int
    @State private var showingUpgradeSheet = false
    @State private var showPaywall = false
    @State private var showingFilterSheet = false
    @State private var selectedMoodFilter: String = "All"
    @State private var selectedDateRange: DateRange = .all
    @State private var selectedSortOption: SortOption = .newestFirst
    @State private var showingSearchSheet = false
    @State private var searchText = ""
    @State private var isSearchActive = false
    
    init() {
        let calendar = Calendar.current
        let today = calendar.component(.day, from: Date())
        _selectedDay = State(initialValue: today)
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("History Records")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Button(action: {
                        showingFilterSheet = true
                    }) {
                        Image(systemName: "line.3.horizontal.decrease")
                            .font(.title2)
                            .foregroundColor(hasActiveFilters() ? .teal : .gray)
                    }
                    
                    Button(action: {
                        showingSearchSheet = true
                    }) {
                        Image(systemName: "magnifyingglass")
                            .font(.title2)
                            .foregroundColor(isSearchActive ? .teal : .gray)
                    }
                }
                .padding(.horizontal)
                .padding(.top)
                
                // Date Navigation
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(getDaysToShow(), id: \.self) { day in
                            Button(action: {
                                selectedDay = day
                                print("📅 Selected day: \(day)")
                            }) {
                                VStack(spacing: 4) {
                                    Text("\(day)")
                                        .font(.headline)
                                        .fontWeight(selectedDay == day ? .bold : .regular)
                                        .foregroundColor(selectedDay == day ? .white : .primary)
                                    
                                    Circle()
                                        .fill(getMoodColor(for: day))
                                        .frame(width: 8, height: 8)
                                }
                                .frame(width: 40, height: 60)
                                .background(selectedDay == day ? Color.teal : Color.clear)
                                .cornerRadius(20)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
                
                // History Timeline
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if viewModel.isLoading {
                            ProgressView("Loading history...")
                                .padding()
                        } else if getEntriesToShow(for: selectedDay).isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "paintbrush.pointed")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray.opacity(0.5))
                                
                                Text(isToday(selectedDay) ? "No drawings yet" : "No drawings on \(getDateString(for: selectedDay))")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                
                                Text(isToday(selectedDay) ? "Start drawing to see your mood history here" : "Try selecting a different date or create a new drawing")
                                    .font(.subheadline)
                                    .foregroundColor(.gray.opacity(0.7))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 50)
                        } else {
                            // Show entries based on premium status, selected date, and filters
                            let entriesToShow = getFilteredEntries()
                            
                            ForEach(entriesToShow) { entry in
                                DrawingEntryCard(entry: entry) {
                                    print("🗑️ Delete callback triggered for entry: \(entry.id)")
                                    
                                    // Haptic feedback for better UX
                                    let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                                    impactFeedback.impactOccurred()
                                    
                                    // Call delete on view model
                                    viewModel.deleteEntry(entry)
                                }
                                .id(entry.id) // Ensure proper updates
                            }
                            
                            // Show premium teaser if user is not premium and has more entries
                            let _ = getEntriesToShow(for: selectedDay)
                            let totalFilteredEntries = viewModel.drawingEntries.filter { entry in
                                let calendar = Calendar.current
                                return calendar.component(.day, from: entry.createdAt) == selectedDay &&
                                       calendar.component(.month, from: entry.createdAt) == calendar.component(.month, from: Date()) &&
                                       calendar.component(.year, from: entry.createdAt) == calendar.component(.year, from: Date())
                            }.count
                            
                            if !revenueCatService.isPremiumUser && totalFilteredEntries > 3 {
                                PremiumTeaserCard(
                                    hiddenEntriesCount: totalFilteredEntries - 3,
                                    onUpgradeTap: {
                                        showPaywall = true
                                    }
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 100)
                }
                .onAppear {
                    viewModel.loadHistory()
                }
                .refreshable {
                    viewModel.refreshHistory()
                }
                .sheet(isPresented: $showingUpgradeSheet) {
                    UpgradePromptSheet()
                }
                .sheet(isPresented: $showPaywall) {
                    SubscriptionSheet(viewModel: ProfileViewModel())
                        .environmentObject(revenueCatService)
                }
                .sheet(isPresented: $showingFilterSheet) {
                    FilterSheet(
                        selectedMoodFilter: $selectedMoodFilter,
                        selectedDateRange: $selectedDateRange,
                        selectedSortOption: $selectedSortOption,
                        availableMoods: getAvailableMoods()
                    )
                }
                .sheet(isPresented: $showingSearchSheet) {
                    SearchSheet(
                        searchText: $searchText,
                        isSearchActive: $isSearchActive,
                        entries: viewModel.drawingEntries,
                        onEntrySelected: { entry in
                            // Handle entry selection if needed
                            showingSearchSheet = false
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getEntriesToShow(for day: Int? = nil) -> [DrawingEntry] {
        var filteredEntries = viewModel.drawingEntries
        
        // Filter by selected day if specified
        if let selectedDay = day {
            let calendar = Calendar.current
            filteredEntries = viewModel.drawingEntries.filter { entry in
                calendar.component(.day, from: entry.createdAt) == selectedDay &&
                calendar.component(.month, from: entry.createdAt) == calendar.component(.month, from: Date()) &&
                calendar.component(.year, from: entry.createdAt) == calendar.component(.year, from: Date())
            }
        }
        
        // Apply premium limits
        if revenueCatService.isPremiumUser {
            return filteredEntries
        } else {
            return Array(filteredEntries.prefix(3))
        }
    }
    
    private func getDaysToShow() -> [Int] {
        let calendar = Calendar.current
        let today = calendar.component(.day, from: Date())
        
        // Show 7 days: 3 days before today, today, and 3 days after today
        let startDay = max(1, today - 3)
        let endDay = min(31, today + 3) // Assuming max 31 days in a month
        
        return Array(startDay...endDay)
    }
    
    private func isToday(_ day: Int) -> Bool {
        let calendar = Calendar.current
        let today = calendar.component(.day, from: Date())
        return day == today
    }
    
    private func getMoodColor(for day: Int) -> Color {
        let calendar = Calendar.current
        let _ = calendar.component(.day, from: Date())
        
        // Check if there are any entries for this day
        let dayEntries = viewModel.drawingEntries.filter { entry in
            calendar.component(.day, from: entry.createdAt) == day
        }
        
        if dayEntries.isEmpty {
            return .gray.opacity(0.3)
        }
        
        // Use the mood color of the most recent entry for that day
        if let latestEntry = dayEntries.first {
            return getMoodColorForMood(latestEntry.detectedMood)
        }
        
        return .gray
    }
    
    private func getMoodColorForMood(_ mood: String) -> Color {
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
        case "melancholy": return .blue
        case "passionate": return .red
        case "intense": return .purple
        case "contemplative": return .indigo
        case "balanced", "gentle": return .green
        case "busy": return .orange
        default: return .gray
        }
    }
    
    private func getDateString(for day: Int) -> String {
        let calendar = Calendar.current
        let today = calendar.component(.day, from: Date())
        
        if day == today {
            return "Today"
        } else if day == today - 1 {
            return "Yesterday"
        } else {
            let currentDate = Date()
            if let targetDate = calendar.date(byAdding: .day, value: day - today, to: currentDate) {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM d"
                return formatter.string(from: targetDate)
            }
            return "Day \(day)"
        }
    }
    
    private func getFilteredEntries() -> [DrawingEntry] {
        var entries = viewModel.drawingEntries
        
        // Apply search filter first
        if isSearchActive && !searchText.isEmpty {
            entries = entries.filter { entry in
                entry.detectedMood.localizedCaseInsensitiveContains(searchText) ||
                entry.formattedDate.localizedCaseInsensitiveContains(searchText) ||
                entry.recommendedPlaces.contains { place in
                    place.name.localizedCaseInsensitiveContains(searchText) ||
                    place.category.localizedCaseInsensitiveContains(searchText)
                }
            }
        }
        
        // Apply mood filter
        if selectedMoodFilter != "All" {
            entries = entries.filter { $0.detectedMood.lowercased() == selectedMoodFilter.lowercased() }
        }
        
        // Apply date range filter
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedDateRange {
        case .today:
            let today = calendar.startOfDay(for: now)
            entries = entries.filter { calendar.startOfDay(for: $0.createdAt) == today }
        case .thisWeek:
            let weekAgo = calendar.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
            entries = entries.filter { $0.createdAt >= weekAgo }
        case .thisMonth:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now
            entries = entries.filter { $0.createdAt >= monthAgo }
        case .all:
            break // No date filtering
        }
        
        // Apply selected day filter if not using date range filter and not searching
        if selectedDateRange == .all && !isSearchActive {
            entries = entries.filter { entry in
                calendar.component(.day, from: entry.createdAt) == selectedDay &&
                calendar.component(.month, from: entry.createdAt) == calendar.component(.month, from: Date()) &&
                calendar.component(.year, from: entry.createdAt) == calendar.component(.year, from: Date())
            }
        }
        
        // Apply sorting
        switch selectedSortOption {
        case .newestFirst:
            entries = entries.sorted { $0.createdAt > $1.createdAt }
        case .oldestFirst:
            entries = entries.sorted { $0.createdAt < $1.createdAt }
        case .byMood:
            entries = entries.sorted { $0.detectedMood < $1.detectedMood }
        }
        
        // Apply premium limits
        if revenueCatService.isPremiumUser {
            return entries
        } else {
            return Array(entries.prefix(3))
        }
    }
    
    private func hasActiveFilters() -> Bool {
        return selectedMoodFilter != "All" || 
               selectedDateRange != .all || 
               selectedSortOption != .newestFirst
    }
    
    private func getAvailableMoods() -> [String] {
        let uniqueMoods = Set(viewModel.drawingEntries.map { $0.detectedMood })
        return ["All"] + Array(uniqueMoods).sorted()
    }
}

struct DrawingEntryCard: View {
    let entry: DrawingEntry
    let onDelete: () -> Void
    @State private var showingDeleteAlert = false
    @State private var showingShareSheet = false
    @State private var showingDrawingDetail = false
    
    var body: some View {
        HStack(spacing: 8) {
            // Time indicator (more compact)
            VStack(alignment: .leading, spacing: 2) {
                Image(systemName: "clock")
                    .foregroundColor(.gray)
                    .font(.caption2)
                
                Text(entry.timeAgo)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            .frame(width: 55, alignment: .leading)
            
            // Drawing thumbnail (larger)
            Button(action: {
                showingDrawingDetail = true
            }) {
                DrawingThumbnail(drawingPaths: entry.drawingPaths)
                    .frame(width: 130, height: 95)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.teal.opacity(0.3), lineWidth: 1)
                    )
            }
            .buttonStyle(PlainButtonStyle())
            
            // Entry details (flexible width)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: entry.moodIcon)
                            .font(.caption)
                            .foregroundColor(getMoodColor(for: entry.detectedMood))
                        
                        Text(entry.detectedMood.capitalized)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(getMoodColor(for: entry.detectedMood).opacity(0.2))
                            .foregroundColor(getMoodColor(for: entry.detectedMood))
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                }
                

            }
            
            // Action buttons
            VStack(spacing: 8) {
                Button(action: {
                    ShareTrackingService.shared.incrementShareCount()
                    showingShareSheet = true
                }) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.blue.opacity(0.7))
                        .font(.caption)
                        .padding(8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: {
                    print("🗑️ Delete button tapped for entry: \(entry.id)")
                    showingDeleteAlert = true
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red.opacity(0.7))
                        .font(.caption)
                        .padding(8)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
        .alert("Delete Drawing", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { 
                print("🗑️ Delete cancelled for entry: \(entry.id)")
            }
            Button("Delete", role: .destructive) {
                print("🗑️ Delete confirmed for entry: \(entry.id)")
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this \(entry.detectedMood.lowercased()) mood drawing? This action cannot be undone.")
        }
        .sheet(isPresented: $showingShareSheet) {
            DrawingShareSheet(activityItems: createShareItems())
        }
        .sheet(isPresented: $showingDrawingDetail) {
            DrawingDetailView(entry: entry)
        }
    }
    
    private func getMoodColor(for mood: String) -> Color {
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
        case "melancholy": return .blue
        case "passionate": return .red
        case "intense": return .purple
        case "contemplative": return .indigo
        case "balanced", "gentle": return .green
        case "busy": return .orange
        default: return .gray
        }
    }
    
    private func createShareItems() -> [Any] {
        var items: [Any] = []
        
        // Create a text description
        let moodText = "I just captured a \(entry.detectedMood.lowercased()) mood in my MoodScape drawing from \(entry.formattedDate)"
        items.append(moodText)
        
        // Add place information if available
        if let primaryPlace = entry.primaryPlace {
            let placeText = "Recommended place: \(primaryPlace.name)"
            items.append(placeText)
        }
        
        // Create a drawing image to share
        if let drawingImage = createDrawingImage() {
            items.append(drawingImage)
        }
        
        return items
    }
    
    private func createDrawingImage() -> UIImage? {
        let size = CGSize(width: 400, height: 400)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // White background
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // Draw the paths
            for drawingPath in entry.drawingPaths {
                let path = drawingPath.path
                let color = drawingPath.swiftUIColor
                
                context.cgContext.setStrokeColor(UIColor(color).cgColor)
                context.cgContext.setLineWidth(drawingPath.strokeWidth)
                context.cgContext.setLineCap(.round)
                context.cgContext.setLineJoin(.round)
                
                context.cgContext.addPath(path.cgPath)
                context.cgContext.strokePath()
            }
        }
    }
}

struct DrawingThumbnail: View {
    let drawingPaths: [DrawingPath]
    
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width / 400, size.height / 400) // Scale down from canvas size
            
            for drawingPath in drawingPaths {
                var scaledPath = Path()
                
                // Scale the path to fit the thumbnail
                let originalPath = drawingPath.path
                scaledPath.addPath(originalPath, transform: CGAffineTransform(scaleX: scale, y: scale))
                
                context.stroke(
                    scaledPath,
                    with: .color(drawingPath.swiftUIColor),
                    lineWidth: max(1.0, drawingPath.strokeWidth * scale)
                )
            }
        }
        .background(Color.white)
        .overlay(
            Group {
                if drawingPaths.isEmpty {
                    Image(systemName: "scribble.variable")
                        .foregroundColor(.gray.opacity(0.5))
                }
            }
        )
    }
}

// MARK: - Premium Teaser Card
struct PremiumTeaserCard: View {
    let hiddenEntriesCount: Int
    let onUpgradeTap: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Blurred entries preview
            VStack(spacing: 8) {
                ForEach(0..<min(2, hiddenEntriesCount), id: \.self) { _ in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.gray.opacity(0.3))
                            .frame(width: 130, height: 95)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(.gray.opacity(0.3))
                                .frame(height: 16)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(.gray.opacity(0.2))
                                .frame(height: 12)
                                .frame(maxWidth: 120)
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .background(Color.white.opacity(0.5))
                    .cornerRadius(12)
                }
            }
            .blur(radius: 3)
            .overlay(
                // Upgrade prompt overlay
                VStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.yellow)
                    
                    Text("Unlock your full mood history with Pro")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                    
                    Text("\(hiddenEntriesCount) more entries available")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Button(action: onUpgradeTap) {
                        Text("Go Pro")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.yellow, .orange]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 40)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .stroke(.yellow.opacity(0.3), lineWidth: 2)
                )
                .padding()
            )
        }
        .padding(.vertical)
    }
}

// MARK: - Upgrade Prompt Sheet
struct UpgradePromptSheet: View {
    @EnvironmentObject private var revenueCatService: RevenueCatService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 60))
                        .foregroundColor(.teal)
                    
                    Text("Unlock Full History")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Get unlimited access to all your mood drawings and track your emotional journey over time")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.top)
                
                // Features
                VStack(spacing: 16) {
                    HistoryFeatureRow(
                        icon: "infinity",
                        title: "Unlimited History",
                        description: "Access all your past mood drawings"
                    )
                    HistoryFeatureRow(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Mood Analytics",
                        description: "Track patterns and insights over time"
                    )
                    HistoryFeatureRow(
                        icon: "square.and.arrow.up",
                        title: "Export & Share",
                        description: "Save and share your mood journey"
                    )
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 12) {
                    Button(action: {
                        dismiss()
                        // Navigate to subscription flow
                    }) {
                        Text("Upgrade to Pro")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.teal, .blue]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                    }
                    
                    Button("Maybe Later") {
                        dismiss()
                    }
                    .foregroundColor(.gray)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Feature Row (for upgrade sheet)
private struct HistoryFeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.teal)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
    }
}

// MARK: - Filter Sheet
struct FilterSheet: View {
    @Binding var selectedMoodFilter: String
    @Binding var selectedDateRange: DateRange
    @Binding var selectedSortOption: SortOption
    let availableMoods: [String]
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Mood Filter Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "face.smiling")
                                .foregroundColor(.teal)
                                .font(.title2)
                            Text("Filter by Mood")
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        
                        // Use flexible flow layout for mood pills
                        FlowLayout(spacing: 8) {
                            ForEach(availableMoods, id: \.self) { mood in
                                Button(action: {
                                    selectedMoodFilter = mood
                                }) {
                                    Text(mood.capitalized)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(selectedMoodFilter == mood ? .white : .primary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(selectedMoodFilter == mood ? Color.teal : Color.gray.opacity(0.1))
                                        .cornerRadius(25)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    
                    // Date Range Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.teal)
                                .font(.title2)
                            Text("Date Range")
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        
                        VStack(spacing: 4) {
                            ForEach(DateRange.allCases, id: \.self) { range in
                                Button(action: {
                                    selectedDateRange = range
                                }) {
                                    HStack {
                                        Text(range.rawValue)
                                            .font(.body)
                                            .foregroundColor(.primary)
                                        
                                        Spacer()
                                        
                                        if selectedDateRange == range {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.teal)
                                                .font(.title3)
                                        } else {
                                            Image(systemName: "circle")
                                                .foregroundColor(.gray.opacity(0.3))
                                                .font(.title3)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(selectedDateRange == range ? Color.teal.opacity(0.1) : Color.clear)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(16)
                        .padding(.horizontal, 4)
                    }
                    
                    // Sort Options Section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "arrow.up.arrow.down")
                                .foregroundColor(.teal)
                                .font(.title2)
                            Text("Sort By")
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        
                        VStack(spacing: 4) {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button(action: {
                                    selectedSortOption = option
                                }) {
                                    HStack {
                                        Text(option.rawValue)
                                            .font(.body)
                                            .foregroundColor(.primary)
                                        
                                        Spacer()
                                        
                                        if selectedSortOption == option {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.teal)
                                                .font(.title3)
                                        } else {
                                            Image(systemName: "circle")
                                                .foregroundColor(.gray.opacity(0.3))
                                                .font(.title3)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(selectedSortOption == option ? Color.teal.opacity(0.1) : Color.clear)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(16)
                        .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .navigationTitle("Filter History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .safeAreaInset(edge: .bottom) {
                // Fixed bottom buttons
                VStack(spacing: 0) {
                    Divider()
                    
                    HStack(spacing: 12) {
                        Button("Reset") {
                            selectedMoodFilter = "All"
                            selectedDateRange = .all
                            selectedSortOption = .newestFirst
                        }
                        .foregroundColor(.teal)
                        .font(.body)
                        .fontWeight(.medium)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.teal, lineWidth: 1.5)
                        )
                        
                        Button("Apply Filters") {
                            dismiss()
                        }
                        .foregroundColor(.white)
                        .font(.body)
                        .fontWeight(.semibold)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(Color.teal)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemBackground))
                }
            }
        }
    }
}

// MARK: - Flow Layout for Mood Pills
struct FlowLayout: Layout {
    let spacing: CGFloat
    
    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
}

struct FlowResult {
    let size: CGSize
    let frames: [CGRect]
    
    init(in maxWidth: CGFloat, subviews: LayoutSubviews, spacing: CGFloat) {
        var frames: [CGRect] = []
        var currentRowY: CGFloat = 0
        var currentRowX: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        
        for subview in subviews {
            let subviewSize = subview.sizeThatFits(.unspecified)
            
            if currentRowX + subviewSize.width > maxWidth && !frames.isEmpty {
                // Move to next row
                currentRowY += currentRowHeight + spacing
                currentRowX = 0
                currentRowHeight = 0
            }
            
            frames.append(CGRect(x: currentRowX, y: currentRowY, width: subviewSize.width, height: subviewSize.height))
            
            currentRowX += subviewSize.width + spacing
            currentRowHeight = max(currentRowHeight, subviewSize.height)
        }
        
        self.frames = frames
        self.size = CGSize(width: maxWidth, height: currentRowY + currentRowHeight)
    }
}

// MARK: - Search Sheet
struct SearchSheet: View {
    @Binding var searchText: String
    @Binding var isSearchActive: Bool
    let entries: [DrawingEntry]
    let onEntrySelected: (DrawingEntry) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var searchResults: [DrawingEntry] = []
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search moods, dates, or places...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .onSubmit {
                            performSearch()
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            searchResults = []
                            isSearchActive = false
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding()
                
                // Search Results
                if searchText.isEmpty {
                    // Show search suggestions
                    VStack(spacing: 24) {
                        Image(systemName: "magnifyingglass.circle")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        VStack(spacing: 12) {
                            Text("Search Your Mood History")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text("Find entries by mood, date, or location")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        
                        // Quick search suggestions
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Try searching for:")
                                .font(.headline)
                                .fontWeight(.medium)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                SearchSuggestionRow(icon: "face.smiling", text: "Moods: calm, happy, sad")
                                SearchSuggestionRow(icon: "calendar", text: "Dates: today, yesterday, September")
                                SearchSuggestionRow(icon: "location", text: "Places: cafe, park, gym")
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if searchResults.isEmpty && isSearchActive {
                    // No results found
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No results found")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Try different keywords or check your spelling")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.7))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Show search results
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(searchResults) { entry in
                                Button(action: {
                                    onEntrySelected(entry)
                                }) {
                                    SearchResultCard(entry: entry, searchText: searchText)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                    }
                }
                
                Spacer()
            }
            .navigationTitle("Search History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        searchText = ""
                        isSearchActive = false
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Search") {
                        performSearch()
                    }
                    .fontWeight(.semibold)
                    .disabled(searchText.isEmpty)
                }
            }
        }
        .onChange(of: searchText) { _, newValue in
            if newValue.isEmpty {
                searchResults = []
                isSearchActive = false
            } else {
                performSearch()
            }
        }
    }
    
    private func performSearch() {
        guard !searchText.isEmpty else {
            searchResults = []
            isSearchActive = false
            return
        }
        
        isSearchActive = true
        searchResults = entries.filter { entry in
            entry.detectedMood.localizedCaseInsensitiveContains(searchText) ||
            entry.formattedDate.localizedCaseInsensitiveContains(searchText) ||
            entry.recommendedPlaces.contains { place in
                place.name.localizedCaseInsensitiveContains(searchText) ||
                place.category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
}

// MARK: - Search Suggestion Row
struct SearchSuggestionRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.teal)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Spacer()
        }
    }
}

// MARK: - Search Result Card
struct SearchResultCard: View {
    let entry: DrawingEntry
    let searchText: String
    
    var body: some View {
        HStack(spacing: 12) {
            // Drawing thumbnail
            DrawingThumbnail(drawingPaths: entry.drawingPaths)
                .frame(width: 60, height: 45)
                .cornerRadius(8)
            
            // Entry details
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    // Mood with highlighting
                    Text(highlightedText(entry.detectedMood.capitalized, searchText: searchText))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(getMoodColor(for: entry.detectedMood).opacity(0.2))
                        .foregroundColor(getMoodColor(for: entry.detectedMood))
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    Text(entry.timeAgo)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                // Date with highlighting
                Text(highlightedText(entry.formattedDate, searchText: searchText))
                    .font(.caption)
                    .foregroundColor(.gray)
                
                // Places with highlighting (if any match)
                if let matchingPlace = entry.recommendedPlaces.first(where: { place in
                    place.name.localizedCaseInsensitiveContains(searchText) ||
                    place.category.localizedCaseInsensitiveContains(searchText)
                }) {
                    HStack {
                        Image(systemName: "location")
                            .foregroundColor(.gray)
                            .font(.caption)
                        
                        Text(highlightedText(matchingPlace.name, searchText: searchText))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray.opacity(0.5))
                .font(.caption)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    private func highlightedText(_ text: String, searchText: String) -> AttributedString {
        var attributedString = AttributedString(text)
        
        if let range = text.range(of: searchText, options: .caseInsensitive) {
            let nsRange = NSRange(range, in: text)
            if let attributedRange = Range(nsRange, in: attributedString) {
                attributedString[attributedRange].backgroundColor = .yellow.opacity(0.3)
                attributedString[attributedRange].foregroundColor = .primary
            }
        }
        
        return attributedString
    }
    
    private func getMoodColor(for mood: String) -> Color {
        switch mood.lowercased() {
        case "calm", "peaceful": return .teal
        case "energetic", "excited": return .orange
        case "joyful", "optimistic", "happy": return .yellow
        case "melancholy", "sad": return .blue
        case "passionate", "angry": return .red
        case "intense", "serious": return .purple
        case "contemplative": return .indigo
        case "balanced", "gentle": return .green
        case "busy", "stressed": return .pink
        default: return .gray
        }
    }
}

// MARK: - Drawing Detail View
struct DrawingDetailView: View {
    let entry: DrawingEntry
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Drawing Display
                VStack(spacing: 16) {
                    Text("Drawing Details")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(entry.formattedDate)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    // Large Drawing View
                    DrawingCanvas(paths: entry.drawingPaths, isInteractive: false)
                        .frame(height: 400)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .gray.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding()
                
                // Mood Info
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: entry.moodIcon)
                            .foregroundColor(getMoodColor(for: entry.detectedMood))
                            .font(.title2)
                        
                        Text(entry.detectedMood.capitalized)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(getMoodColor(for: entry.detectedMood))
                        
                        Spacer()
                    }
                    

                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func getMoodColor(for mood: String) -> Color {
        switch mood.lowercased() {
        case "happy", "joyful", "excited": return .yellow
        case "calm", "peaceful", "relaxed": return .green
        case "sad", "melancholy", "down": return .blue
        case "angry", "frustrated", "irritated": return .red
        case "anxious", "worried", "nervous": return .orange
        case "creative", "inspired", "artistic": return .purple
        case "energetic", "motivated", "active": return .pink
        default: return .teal
        }
    }
}

// MARK: - Drawing Canvas (Non-interactive)
struct DrawingCanvas: View {
    let paths: [DrawingPath]
    let isInteractive: Bool
    
    var body: some View {
        Canvas { context, size in
            print("🎨 DrawingCanvas: Rendering \(paths.count) paths on canvas size: \(size)")
            
            for (index, drawingPath) in paths.enumerated() {
                let color = drawingPath.swiftUIColor
                let strokeWidth = max(2.0, drawingPath.strokeWidth)
                
                print("🎨 Path \(index): points=\(drawingPath.points.count), strokeWidth=\(strokeWidth)")
                
                // Always draw from points for consistency
                if !drawingPath.points.isEmpty {
                    var reconstructedPath = Path()
                    let points = drawingPath.points
                    
                    // Check if points are normalized (0-1 range) or absolute coordinates
                    let isNormalized = points.allSatisfy { $0.x <= 1.0 && $0.y <= 1.0 && $0.x >= 0.0 && $0.y >= 0.0 }
                    
                    let firstPoint: CGPoint
                    if isNormalized {
                        // Convert normalized coordinates to canvas coordinates
                        firstPoint = CGPoint(
                            x: points[0].x * size.width,
                            y: points[0].y * size.height
                        )
                    } else {
                        // Use absolute coordinates as-is
                        firstPoint = points[0].cgPoint
                    }
                    
                    reconstructedPath.move(to: firstPoint)
                    
                    for point in points.dropFirst() {
                        let canvasPoint: CGPoint
                        if isNormalized {
                            canvasPoint = CGPoint(
                                x: point.x * size.width,
                                y: point.y * size.height
                            )
                        } else {
                            canvasPoint = point.cgPoint
                        }
                        reconstructedPath.addLine(to: canvasPoint)
                    }
                    
                    context.stroke(
                        reconstructedPath,
                        with: .color(color),
                        style: StrokeStyle(
                            lineWidth: strokeWidth,
                            lineCap: .round,
                            lineJoin: .round
                        )
                    )
                    print("🎨 Drew path \(index) from \(points.count) points (normalized: \(isNormalized))")
                }
            }
        }
        .overlay(
            Group {
                if paths.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "scribble.variable")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("No drawing data")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.5))
                    }
                }
            }
        )
    }
}



#Preview {
    HistoryView()
        .environmentObject(RevenueCatService.shared)
}

// MARK: - Drawing Share Sheet
struct DrawingShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: applicationActivities
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}