import SwiftUI
import CoreLocation

struct AllRecommendationsView: View {
    let detectedMood: String
    let places: [Place]
    let userLocation: CLLocation?
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: String = "All"
    @State private var sortBy: SortOption = .distance
    
    enum SortOption: String, CaseIterable {
        case distance = "Distance"
        case rating = "Rating"
        case name = "Name"
    }
    
    let categories = [
        "All", "Cafe", "Restaurant", "Park", "Library", "Gym", 
        "Shopping", "Fun", "Art", "Nature", "Wellness"
    ]
    
    var filteredAndSortedPlaces: [Place] {
        var filtered = places
        
        // Filter by category
        if selectedCategory != "All" {
            filtered = filtered.filter { place in
                place.category.localizedCaseInsensitiveContains(selectedCategory)
            }
        }
        
        // Sort by selected option
        switch sortBy {
        case .distance:
            filtered.sort { ($0.distance ?? 0) < ($1.distance ?? 0) }
        case .rating:
            filtered.sort { $0.rating > $1.rating }
        case .name:
            filtered.sort { $0.name < $1.name }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with mood info
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: getMoodIcon(for: detectedMood))
                            .foregroundColor(getMoodColor(for: detectedMood))
                            .font(.title2)
                        
                        Text("Place Recommendations for \(detectedMood.capitalized) Mood")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                    }
                    
                    Text("\(filteredAndSortedPlaces.count) places found")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                .background(Color(.systemGray6))
                
                // Filters and Sort
                VStack(spacing: 12) {
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(categories, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    Text(category)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(selectedCategory == category ? getMoodColor(for: detectedMood) : Color.gray.opacity(0.1))
                                        .foregroundColor(selectedCategory == category ? .white : .primary)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Sort Options
                    HStack {
                        Text("Sort by:")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Menu {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button(action: {
                                    sortBy = option
                                }) {
                                    HStack {
                                        Text(option.rawValue)
                                        if sortBy == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                Text(sortBy.rawValue)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                            }
                            .foregroundColor(getMoodColor(for: detectedMood))
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
                .background(Color(.systemBackground))
                
                Divider()
                
                // Places List
                if filteredAndSortedPlaces.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "location.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        
                        Text("No places found")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Try selecting a different category or check back later for more recommendations.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredAndSortedPlaces) { place in
                                DetailedPlaceCard(
                                    place: place,
                                    userLocation: userLocation,
                                    moodColor: getMoodColor(for: detectedMood)
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("All Recommendations")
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
    
    // Helper methods
    private func getMoodIcon(for mood: String) -> String {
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
        default: return "face.dashed.fill"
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
        default: return .gray
        }
    }
}

struct DetailedPlaceCard: View {
    let place: Place
    let userLocation: CLLocation?
    let moodColor: Color
    
    @StateObject private var savedPlacesService = SavedPlacesService.shared
    @State private var showingShareSheet = false
    
    private var distanceText: String {
        guard let userLocation = userLocation else { return "Distance unknown" }
        let distance = userLocation.distance(from: place.location) / 1000 // Convert to km
        return String(format: "%.1fkm", distance)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Place image
            EnhancedAsyncImage(
                url: URL(string: place.imageURL ?? ""),
                height: 200,
                cornerRadius: 0
            )
            .overlay(
                // Rating and favorite overlay
                VStack {
                    HStack {
                        Spacer()
                        
                        HStack(spacing: 8) {
                            Button(action: {
                                showingShareSheet = true
                            }) {
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundColor(.white)
                                    .font(.title2)
                                    .padding(8)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                            
                            Button(action: {
                                savedPlacesService.togglePlace(place)
                            }) {
                                Image(systemName: savedPlacesService.isPlaceSaved(place) ? "heart.fill" : "heart")
                                    .foregroundColor(savedPlacesService.isPlaceSaved(place) ? .red : .white)
                                    .font(.title2)
                                    .padding(8)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                        }
                    }
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                            Text(String(format: "%.1f", place.rating))
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(12)
                    }
                }
                .padding(12)
            )
            
            // Place details
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(place.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .lineLimit(2)
                        
                        Text(place.address)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                }
                
                // Tags and info
                HStack {
                    Text(place.category.capitalized)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(moodColor.opacity(0.1))
                        .foregroundColor(moodColor)
                        .cornerRadius(8)
                    
                    if let isOpen = place.isOpen {
                        Text(isOpen ? "Open" : "Closed")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(isOpen ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            .foregroundColor(isOpen ? .green : .red)
                            .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    Text(distanceText)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                }
                
                // Price level
                if let priceLevel = place.priceLevel {
                    HStack {
                        Text("Price:")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text(String(repeating: "$", count: priceLevel))
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(moodColor)
                        
                        Spacer()
                    }
                }
                
                // Action buttons
                HStack(spacing: 12) {
                    Button(action: {
                        // Handle directions action
                    }) {
                        HStack {
                            Image(systemName: "location.fill")
                            Text("Directions")
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(moodColor)
                        .cornerRadius(20)
                    }
                    
                    Button(action: {
                        // Handle call action
                    }) {
                        HStack {
                            Image(systemName: "phone.fill")
                            Text("Call")
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(moodColor)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(moodColor.opacity(0.1))
                        .cornerRadius(20)
                    }
                    
                    Spacer()
                }
            }
            .padding()
        }
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .gray.opacity(0.1), radius: 8, x: 0, y: 4)
        .sheet(isPresented: $showingShareSheet) {
            AllRecommendationsShareSheet(place: place)
        }
    }
}

// MARK: - Share Sheet for All Recommendations
struct AllRecommendationsShareSheet: UIViewControllerRepresentable {
    let place: Place
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let shareText = """
        Check out this place I found on MoodScape! 🎨
        
        📍 \(place.name)
        ⭐ \(String(format: "%.1f", place.rating)) stars
        📍 \(place.address)
        
        Perfect for a \(place.category) experience!
        
        #MoodScape #PlaceRecommendation
        """
        
        let activityViewController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        // Track when share is completed
        activityViewController.completionWithItemsHandler = { _, completed, _, _ in
            if completed {
                ShareTrackingService.shared.incrementShareCount()
            }
        }
        
        return activityViewController
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    AllRecommendationsView(
        detectedMood: "Happy",
        places: [
            Place(
                id: "1",
                name: "Sunshine Cafe",
                category: "cafe",
                address: "123 Happy Street, San Francisco, CA",
                latitude: 37.7749,
                longitude: -122.4194,
                rating: 4.5,
                priceLevel: 2,
                imageURL: "https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=400&h=300&fit=crop&crop=center",
                isOpen: true,
                distance: 0.5
            ),
            Place(
                id: "2",
                name: "Golden Gate Park",
                category: "park",
                address: "Golden Gate Park, San Francisco, CA",
                latitude: 37.7694,
                longitude: -122.4862,
                rating: 4.8,
                priceLevel: 1,
                imageURL: "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&h=300&fit=crop&crop=center",
                isOpen: true,
                distance: 1.2
            )
        ],
        userLocation: CLLocation(latitude: 37.7749, longitude: -122.4194)
    )
}