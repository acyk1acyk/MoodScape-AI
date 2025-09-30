import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var savedPlacesService = SavedPlacesService.shared
    @StateObject private var historyViewModel = HistoryViewModel()
    @StateObject private var localizationService = LocalizationService.shared
    @EnvironmentObject var appSettings: AppSettings
    @State private var showingSubscriptionSheet = false
    @State private var showingMoodDiary = false
    @State private var showingSavedPlaces = false
    @State private var showingMyCreations = false
    @State private var showingPrivacySettings = false
    @State private var showingNotificationSettings = false
    @State private var showingHelpFeedback = false
    @State private var showingAbout = false
    @State private var showingEditProfile = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Header
                    VStack(spacing: 16) {
                        // Profile Image with Premium Badge
                        ZStack {
                            if let profileImage = UserProfileService.shared.userProfile.profileImage {
                                Image(uiImage: profileImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    gradient: Gradient(colors: viewModel.isPremiumUser ? 
                                                              [.yellow, .orange] : 
                                                              [viewModel.userColor.color, viewModel.userColor.color.opacity(0.7)]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 4
                                            )
                                    )
                            } else {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: viewModel.isPremiumUser ? 
                                                              [.yellow, .orange] : 
                                                              [viewModel.userColor.color, viewModel.userColor.color.opacity(0.7)]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .overlay(
                                        Image(systemName: viewModel.userIcon)
                                            .font(.system(size: 50))
                                            .foregroundColor(.white)
                                    )
                            }
                            
                            // Premium Badge
                            if viewModel.isPremiumUser {
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        Image(systemName: "crown.fill")
                                            .foregroundColor(.yellow)
                                            .font(.title2)
                                            .background(
                                                Circle()
                                                    .fill(.white)
                                                    .frame(width: 32, height: 32)
                                            )
                                    }
                                }
                                .frame(width: 120, height: 120)
                            }
                        }
                        
                        // Edit Profile Button
                        Button(action: {
                            showingEditProfile = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "pencil")
                                    .font(.caption)
                                Text(localizationService.localizedString(key: "edit_profile"))
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.teal)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.teal.opacity(0.1))
                                    .stroke(Color.teal.opacity(0.3), lineWidth: 1)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // Name and tagline
                        VStack(spacing: 8) {
                            HStack {
                                Text(viewModel.userName)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                if viewModel.isPremiumUser {
                                    Text("PRO")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            Capsule()
                                                .fill(LinearGradient(
                                                    gradient: Gradient(colors: [.yellow, .orange]),
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                ))
                                        )
                                }
                            }
                            
                            Text(viewModel.isPremiumUser ? 
                                 "Premium member • Unlimited creativity" : 
                                 viewModel.userBio)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                    
                    // Premium Status or Subscription Options
                    if viewModel.isPremiumUser {
                        // Premium Status Card
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text(localizationService.localizedString(key: "premium_active"))
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            
                            Text(localizationService.localizedString(key: "premium_active_desc"))
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.green.opacity(0.1))
                                .stroke(.green.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    } else {
                        // Subscription Promotion
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                Text(localizationService.localizedString(key: "upgrade_to_premium"))
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            
                            Text(localizationService.localizedString(key: "upgrade_desc"))
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Button(action: {
                                showingSubscriptionSheet = true
                            }) {
                                Text(localizationService.localizedString(key: "view_plans"))
                                    .font(.headline)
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
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.teal.opacity(0.1))
                                .stroke(.teal.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                    
                    // Stats Dashboard
                    HStack(spacing: 40) {
                        StatItem(number: "\(historyViewModel.drawingEntries.count)", label: localizationService.localizedString(key: "mood_records"))
                        StatItem(number: "\(savedPlacesService.savedPlaces.count)", label: localizationService.localizedString(key: "saved_places"))
                        StatItem(number: "\(getSharesCount())", label: localizationService.localizedString(key: "shares"))
                    }
                    .padding(.horizontal)
                    
                    // Menu Options
                    VStack(spacing: 0) {
                        Button(action: {
                            showingMoodDiary = true
                        }) {
                            MenuRow(icon: "chart.line.uptrend.xyaxis", title: localizationService.localizedString(key: "my_mood_diary"), showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            showingSavedPlaces = true
                        }) {
                            MenuRow(icon: "bookmark.fill", title: localizationService.localizedString(key: "saved_places"), showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            showingMyCreations = true
                        }) {
                            MenuRow(icon: "paintbrush.fill", title: localizationService.localizedString(key: "my_creations"), showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        // Language Selection
                        Menu {
                            ForEach(AppLanguage.allCases, id: \.self) { language in
                                Button(action: {
                                    appSettings.selectedLanguage = language
                                }) {
                                    HStack {
                                        Text(language.displayName)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        if appSettings.selectedLanguage == language {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.teal)
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "globe")
                                    .foregroundColor(.teal)
                                    .frame(width: 24)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(localizationService.localizedString(key: "language"))
                                        .font(.body)
                                        .foregroundColor(.primary)
                                    Text(appSettings.selectedLanguage.displayName)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                                    .font(.caption)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 16)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        Button(action: {
                            showingPrivacySettings = true
                        }) {
                            MenuRow(icon: "lock.fill", title: "Privacy Settings", showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            showingNotificationSettings = true
                        }) {
                            MenuRow(icon: "bell.fill", title: "Notification Settings", showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: appSettings.isDarkMode ? "moon.fill" : "sun.max.fill")
                                    .foregroundColor(.teal)
                                    .frame(width: 24)
                                
                                Text(localizationService.localizedString(key: "dark_mode"))
                                    .font(.body)
                            }
                            
                            Spacer()
                            
                            Toggle("", isOn: $appSettings.isDarkMode)
                                .labelsHidden()
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 16)
                        
                        Divider()
                            .padding(.vertical, 8)
                        
                        if viewModel.isPremiumUser {
                            Button(action: {
                                viewModel.restorePurchases()
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: "arrow.clockwise")
                                        .foregroundColor(.teal)
                                        .frame(width: 24)
                                    
                                    Text("Restore Purchases")
                                        .font(.body)
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    if viewModel.isLoading {
                                        ProgressView()
                                            .scaleEffect(0.8)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 16)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .disabled(viewModel.isLoading)
                            
                            Divider()
                                .padding(.vertical, 8)
                        }
                        
                        Button(action: {
                            showingHelpFeedback = true
                        }) {
                            MenuRow(icon: "questionmark.circle.fill", title: "Help & Feedback", showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        Button(action: {
                            showingAbout = true
                        }) {
                            MenuRow(icon: "info.circle.fill", title: "About MoodScape AI", showChevron: true)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationTitle(localizationService.localizedString(key: "profile"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showingSubscriptionSheet) {
            SubscriptionSheet(viewModel: viewModel)
        }
        .sheet(isPresented: $showingMoodDiary) {
            MoodDiarySheet(entries: historyViewModel.drawingEntries)
        }
        .sheet(isPresented: $showingSavedPlaces) {
            SavedPlacesSheet(savedPlaces: savedPlacesService.savedPlaces)
        }
        .sheet(isPresented: $showingMyCreations) {
            MyCreationsSheet(entries: historyViewModel.drawingEntries)
        }
        .sheet(isPresented: $showingPrivacySettings) {
            PrivacySettingsSheet()
        }
        .sheet(isPresented: $showingNotificationSettings) {
            NotificationSettingsSheet()
        }
        .sheet(isPresented: $showingHelpFeedback) {
            HelpFeedbackSheet()
        }
        .sheet(isPresented: $showingAbout) {
            AboutSheet()
        }
        .sheet(isPresented: $showingEditProfile) {
            EditProfileSheet(viewModel: viewModel)
        }
        .onAppear {
            loadSubscriptionData()
            historyViewModel.loadHistory()
        }
    }
    
    // MARK: - Private Methods
    private func loadSubscriptionData() {
        viewModel.loadSubscriptionData()
    }
    
    private func getSharesCount() -> Int {
        return ShareTrackingService.shared.getShareCount()
    }
}

struct StatItem: View {
    let number: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(number)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.teal)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
    }
}

struct MenuRow: View {
    let icon: String
    let title: String
    let showChevron: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.teal)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            if showChevron {
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 16)
    }
}

// MARK: - Mood Diary Sheet
struct MoodDiarySheet: View {
    let entries: [DrawingEntry]
    @StateObject private var historyViewModel = HistoryViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if entries.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No Mood Records Yet")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Start drawing to track your mood journey")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(historyViewModel.drawingEntries) { entry in
                                MoodDiaryCard(entry: entry) {
                                    historyViewModel.deleteEntry(entry)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("My Mood Diary")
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
}

// MARK: - Saved Places Sheet
struct SavedPlacesSheet: View {
    let savedPlaces: [Place]
    @StateObject private var savedPlacesService = SavedPlacesService.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if savedPlaces.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No Saved Places Yet")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Save places from recommendations to see them here")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(savedPlaces) { place in
                                SavedPlaceCard(place: place)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Saved Places")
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
}

// MARK: - My Creations Sheet
struct MyCreationsSheet: View {
    let entries: [DrawingEntry]
    @StateObject private var historyViewModel = HistoryViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                if entries.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "paintbrush.pointed")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No Creations Yet")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Your drawings will appear here")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                            ForEach(historyViewModel.drawingEntries) { entry in
                                CreationCard(entry: entry) {
                                    historyViewModel.deleteEntry(entry)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("My Creations")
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
}

// MARK: - Supporting Card Views
struct MoodDiaryCard: View {
    let entry: DrawingEntry
    let onDelete: (() -> Void)?
    @State private var showingDeleteAlert = false
    @State private var showingShareSheet = false
    
    var body: some View {
        HStack(spacing: 12) {
            DrawingThumbnail(drawingPaths: entry.drawingPaths)
                .frame(width: 60, height: 45)
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.detectedMood.capitalized)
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
                
                Text(entry.formattedDate)
                    .font(.caption)
                    .foregroundColor(.gray)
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
                        .padding(6)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(6)
                }
                
                if onDelete != nil {
                    Button(action: {
                        showingDeleteAlert = true
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red.opacity(0.7))
                            .font(.caption)
                            .padding(6)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
        .alert("Delete Drawing", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete?()
            }
        } message: {
            Text("Are you sure you want to delete this \(entry.detectedMood.lowercased()) mood drawing? This action cannot be undone.")
        }
        .sheet(isPresented: $showingShareSheet) {
            DrawingShareSheet(activityItems: createShareItems())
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
        default: return .gray
        }
    }
}

struct SavedPlaceCard: View {
    let place: Place
    @StateObject private var savedPlacesService = SavedPlacesService.shared
    @State private var showingShareSheet = false
    
    var body: some View {
        HStack(spacing: 12) {
            EnhancedAsyncImage(
                url: URL(string: place.imageURL ?? ""),
                width: 60,
                height: 45,
                cornerRadius: 8
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(place.category.capitalized)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                HStack {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text(String(format: "%.1f", place.rating))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        ShareTrackingService.shared.incrementShareCount()
                        showingShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        savedPlacesService.removePlace(place)
                    }) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(place: place)
        }
    }
}

struct CreationCard: View {
    let entry: DrawingEntry
    let onDelete: () -> Void
    @State private var showingDeleteAlert = false
    @State private var showingShareSheet = false
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                DrawingThumbnail(drawingPaths: entry.drawingPaths)
                    .frame(height: 120)
                    .cornerRadius(8)
                
                // Action buttons overlay
                VStack {
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            ShareTrackingService.shared.incrementShareCount()
                            showingShareSheet = true
                        }) {
                            Image(systemName: "square.and.arrow.up.fill")
                                .foregroundColor(.white)
                                .font(.caption)
                                .padding(6)
                                .background(Color.blue.opacity(0.8))
                                .cornerRadius(6)
                        }
                        
                        Button(action: {
                            showingDeleteAlert = true
                        }) {
                            Image(systemName: "trash.fill")
                                .foregroundColor(.white)
                                .font(.caption)
                                .padding(6)
                                .background(Color.red.opacity(0.8))
                                .cornerRadius(6)
                        }
                    }
                    Spacer()
                }
                .padding(6)
            }
            
            VStack(spacing: 4) {
                Text(entry.detectedMood.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(getMoodColor(for: entry.detectedMood).opacity(0.2))
                    .foregroundColor(getMoodColor(for: entry.detectedMood))
                    .cornerRadius(6)
                
                Text(entry.formattedDate)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.1), radius: 3, x: 0, y: 1)
        .alert("Delete Drawing", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this \(entry.detectedMood.lowercased()) mood drawing? This action cannot be undone.")
        }
        .sheet(isPresented: $showingShareSheet) {
            DrawingShareSheet(activityItems: createShareItems())
        }
    }
    
    private func createShareItems() -> [Any] {
        var items: [Any] = []
        
        // Create a text description
        let moodText = "Check out my \(entry.detectedMood.lowercased()) mood creation from \(entry.formattedDate) 🎨"
        items.append(moodText)
        
        // Add place information if available
        if let primaryPlace = entry.primaryPlace {
            let placeText = "Inspired by: \(primaryPlace.name)"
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
        default: return .gray
        }
    }
}

// MARK: - Privacy Settings Sheet
struct PrivacySettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dataCollection = true
    @State private var analytics = false
    @State private var locationTracking = true
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Data & Privacy")) {
                    Toggle("Data Collection", isOn: $dataCollection)
                    Toggle("Analytics", isOn: $analytics)
                    Toggle("Location Tracking", isOn: $locationTracking)
                }
                
                Section(header: Text("Account")) {
                    Button("Delete Account") {
                        // Handle account deletion
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Privacy Settings")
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
}

// MARK: - Notification Settings Sheet
struct NotificationSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var moodReminders = true
    @State private var placeRecommendations = true
    @State private var weeklyReports = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Notifications")) {
                    Toggle("Mood Reminders", isOn: $moodReminders)
                    Toggle("Place Recommendations", isOn: $placeRecommendations)
                    Toggle("Weekly Reports", isOn: $weeklyReports)
                }
                
                Section(header: Text("Timing")) {
                    HStack {
                        Text("Reminder Time")
                        Spacer()
                        Text("9:00 AM")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Notifications")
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
}

// MARK: - Help & Feedback Sheet
struct HelpFeedbackSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var feedbackText = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // FAQ Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Frequently Asked Questions")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        FAQItem(question: "How does mood detection work?", answer: "Our AI analyzes your drawing patterns, colors, and strokes to detect emotional states.")
                        FAQItem(question: "Can I export my drawings?", answer: "Yes! Premium users can export drawings and mood data in various formats.")
                        FAQItem(question: "How accurate are place recommendations?", answer: "We use advanced algorithms combining your mood, location, and preferences for personalized suggestions.")
                    }
                    
                    // Contact Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Send Feedback")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        TextEditor(text: $feedbackText)
                            .frame(height: 120)
                            .padding(8)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        
                        Button("Send Feedback") {
                            // Handle feedback submission
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.teal)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("Help & Feedback")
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
}

struct FAQItem: View {
    let question: String
    let answer: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: {
                withAnimation {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Text(question)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.gray)
                }
            }
            
            if isExpanded {
                Text(answer)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.leading)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

// MARK: - About Sheet
struct AboutSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // App Icon and Info
                    VStack(spacing: 16) {
                        Image(systemName: "paintbrush.pointed.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.teal)
                        
                        Text("MoodScape AI")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Text("Express your emotions through art and discover places that match your mood")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    // Features
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Features")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        FeatureItem(icon: "brain.head.profile", title: "AI Mood Detection", description: "Advanced algorithms analyze your drawings to detect emotional states")
                        FeatureItem(icon: "location.fill", title: "Smart Recommendations", description: "Personalized place suggestions based on your current mood")
                        FeatureItem(icon: "chart.line.uptrend.xyaxis", title: "Mood Tracking", description: "Track your emotional journey over time with detailed analytics")
                        FeatureItem(icon: "square.and.arrow.up", title: "Share & Export", description: "Share your creations and export your mood data")
                    }
                    
                    // Credits
                    VStack(spacing: 8) {
                        Text("© 2025 MoodScape AI. All rights reserved.")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
            }
            .navigationTitle("About")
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
}

struct FeatureItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.teal)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppSettings.shared)
}

// MARK: - Subscription Sheet
struct SubscriptionSheet: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text("MoodScape AI Premium")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Unlock your creative potential with unlimited access to all premium features")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top)
                    
                    // Premium Features
                    VStack(spacing: 16) {
                        FeatureRow(icon: "paintbrush.pointed.fill", title: "Unlimited Drawings", description: "Create as many mood drawings as you want")
                        FeatureRow(icon: "brain.head.profile", title: "Advanced Mood Analysis", description: "Get detailed insights into your emotional patterns")
                        FeatureRow(icon: "square.and.arrow.up", title: "Export & Share", description: "Export your drawings and mood history")
                        FeatureRow(icon: "star.fill", title: "Premium Places", description: "Access exclusive location recommendations")
                        FeatureRow(icon: "icloud.fill", title: "Cloud Sync", description: "Sync your data across all devices")
                        FeatureRow(icon: "eye.slash.fill", title: "No Ads", description: "Enjoy an ad-free creative experience")
                    }
                    .padding(.horizontal)
                    
                    // Subscription Products
                    if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.2)
                            Text("Loading subscription options...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .frame(height: 100)
                    } else if viewModel.products.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 40))
                                .foregroundColor(.orange)
                            Text("No subscription options available")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Button("Retry") {
                                loadSubscriptionData()
                            }
                            .buttonStyle(.bordered)
                        }
                        .frame(height: 100)
                    } else {
                        VStack(spacing: 12) {
                            Text("Choose Your Plan")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            ForEach(viewModel.products, id: \.productIdentifier) { product in
                                ProductCard(product: product, viewModel: viewModel)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Restore Purchases
                    Button(action: {
                        viewModel.restorePurchases()
                    }) {
                        Text("Restore Purchases")
                            .font(.subheadline)
                            .foregroundColor(.teal)
                    }
                    .disabled(viewModel.isLoading)
                    
                    Spacer(minLength: 50)
                }
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func loadSubscriptionData() {
        viewModel.loadSubscriptionData()
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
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

// MARK: - Product Card
struct ProductCard: View {
    let product: MockStoreProduct
    @ObservedObject var viewModel: ProfileViewModel
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.displayName)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(viewModel.subscriptionPeriod(for: product))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(viewModel.formattedPrice(for: product))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.teal)
                    
                    Text("per \(product.subscriptionPeriod.lowercased())")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Button(action: {
                purchaseProduct(product)
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    
                    Text(isLoading ? "Processing..." : "Subscribe")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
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
            .disabled(isLoading)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.teal.opacity(0.1))
                .stroke(.teal.opacity(0.3), lineWidth: 1)
        )
    }
    
    private func purchaseProduct(_ product: MockStoreProduct) {
        isLoading = true
        viewModel.purchaseProduct(product)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isLoading = false
        }
    }
    

}

// MARK: - Edit Profile Sheet
struct EditProfileSheet: View {
    @ObservedObject var viewModel: ProfileViewModel
    @StateObject private var userProfileService = UserProfileService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var editedName: String = ""
    @State private var editedBio: String = ""
    @State private var selectedIcon: String = ""
    @State private var selectedColor: ProfileColor = .teal
    @State private var showingImagePicker = false
    @State private var showingImageSourceAlert = false
    @State private var selectedImage: UIImage?
    @State private var imageSourceType: UIImagePickerController.SourceType = .photoLibrary
    
    let availableIcons = [
        "person.fill", "person.circle.fill", "face.smiling.fill", "heart.fill",
        "star.fill", "moon.fill", "sun.max.fill", "leaf.fill", "flame.fill",
        "drop.fill", "snowflake", "bolt.fill", "cloud.fill", "rainbow"
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Image Section
                    VStack(spacing: 16) {
                        Text("Profile Picture")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        VStack(spacing: 12) {
                            // Current Profile Image
                            ZStack {
                                if let selectedImage = selectedImage {
                                    Image(uiImage: selectedImage)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                } else if let profileImage = userProfileService.userProfile.profileImage {
                                    Image(uiImage: profileImage)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [selectedColor.color, selectedColor.color.opacity(0.7)]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 120, height: 120)
                                        .overlay(
                                            Image(systemName: selectedIcon)
                                                .font(.system(size: 50))
                                                .foregroundColor(.white)
                                        )
                                }
                                
                                // Edit overlay
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        Button(action: {
                                            showingImageSourceAlert = true
                                        }) {
                                            Image(systemName: "camera.fill")
                                                .foregroundColor(.white)
                                                .font(.system(size: 16))
                                                .padding(8)
                                                .background(Color.teal)
                                                .clipShape(Circle())
                                        }
                                    }
                                }
                                .frame(width: 120, height: 120)
                            }
                            
                            // Remove custom image button
                            if selectedImage != nil || userProfileService.userProfile.hasCustomImage {
                                Button(action: {
                                    selectedImage = nil
                                    userProfileService.updateProfileImage(nil)
                                }) {
                                    Text("Remove Custom Photo")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            Capsule()
                                                .fill(Color.red.opacity(0.1))
                                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }
                    }
                    
                    // Name Section
                    VStack(spacing: 8) {
                        Text("Name")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        TextField("Enter your name", text: $editedName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Bio Section
                    VStack(spacing: 8) {
                        Text("Bio")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        TextField("Tell us about yourself", text: $editedBio, axis: .vertical)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .lineLimit(3...6)
                    }
                    
                    // Icon Selection (only shown if no custom image)
                    if selectedImage == nil && !userProfileService.userProfile.hasCustomImage {
                        VStack(spacing: 12) {
                            Text("Profile Icon")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                                ForEach(availableIcons, id: \.self) { icon in
                                    Button(action: {
                                        selectedIcon = icon
                                    }) {
                                        Image(systemName: icon)
                                            .font(.title2)
                                            .foregroundColor(selectedIcon == icon ? .white : selectedColor.color)
                                            .frame(width: 40, height: 40)
                                            .background(
                                                Circle()
                                                    .fill(selectedIcon == icon ? selectedColor.color : selectedColor.color.opacity(0.1))
                                                    .stroke(selectedColor.color.opacity(0.3), lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }
                    }
                    
                    // Color Selection
                    VStack(spacing: 12) {
                        Text("Profile Color")
                            .font(.headline)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                            ForEach(ProfileColor.allCases, id: \.self) { color in
                                Button(action: {
                                    selectedColor = color
                                }) {
                                    Circle()
                                        .fill(color.color)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Circle()
                                                .stroke(.white, lineWidth: selectedColor == color ? 3 : 0)
                                        )
                                        .overlay(
                                            Circle()
                                                .stroke(color.color.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }
                    }
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProfile()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage, sourceType: imageSourceType)
        }
        .alert("Choose Photo Source", isPresented: $showingImageSourceAlert) {
            Button("Camera") {
                imageSourceType = .camera
                showingImagePicker = true
            }
            Button("Photo Library") {
                imageSourceType = .photoLibrary
                showingImagePicker = true
            }
            Button("Cancel", role: .cancel) { }
        }
        .onAppear {
            loadCurrentProfile()
        }
        .onChange(of: selectedImage) { _, newImage in
            if let image = newImage {
                userProfileService.updateProfileImage(image)
            }
        }
    }
    
    private func loadCurrentProfile() {
        let profile = userProfileService.userProfile
        editedName = profile.name
        editedBio = profile.bio
        selectedIcon = profile.profileIcon
        selectedColor = profile.profileColor
    }
    
    private func saveProfile() {
        userProfileService.updateName(editedName)
        userProfileService.updateBio(editedBio)
        userProfileService.updateIcon(selectedIcon)
        userProfileService.updateColor(selectedColor)
        
        // Update the view model to reflect changes
        viewModel.loadUserProfile()
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}