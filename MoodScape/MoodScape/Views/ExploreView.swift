import SwiftUI
import CoreLocation

struct ExploreView: View {
    @StateObject private var viewModel = ExploreViewModel()
    @State private var selectedCategory: String = ""
    
    let categories = [
        ("All", "circle.grid.3x3.fill"),
        ("Cafe", "cup.and.saucer.fill"),
        ("Diner", "fork.knife"),
        ("Park", "tree.fill"),
        ("Library", "book.fill"),
        ("Gym", "figure.run"),
        ("Shopping", "bag.fill"),
        ("Fun", "theatermasks.fill"),
        ("Art", "paintbrush.pointed.fill"),
        ("Nature", "leaf.fill"),
        ("Wellness", "heart.circle.fill")
    ]
    
    // Computed property to filter places based on selected category
    var filteredPlaces: [Place] {
        if selectedCategory == "All" || selectedCategory.isEmpty {
            return viewModel.recommendedPlaces
        } else {
            return viewModel.recommendedPlaces.filter { place in
                place.category.localizedCaseInsensitiveContains(selectedCategory)
            }
        }
    }

    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("MoodScape AI")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    UserProfileButton()
                    
                    SettingsButton()
                }
                .padding(.horizontal)
                .padding(.top)
                .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Mood Selection Pills
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(viewModel.availableMoods, id: \.self) { mood in
                                    Button(action: {
                                        print("🎯 Mood button tapped: \(mood)")
                                        selectedCategory = "All" // Auto-select "All" when mood is chosen
                                        Task {
                                            await viewModel.fetchRecommendations(for: mood)
                                        }
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: viewModel.getMoodIcon(for: mood))
                                                .font(.caption)
                                                .foregroundColor(viewModel.selectedMood == mood ? .white : viewModel.getMoodColor(for: mood))
                                            Text(mood)
                                                .font(.system(size: 14, weight: .medium))
                                                .lineLimit(1)
                                                .fixedSize()
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(viewModel.selectedMood == mood ? viewModel.getMoodColor(for: mood) : Color.gray.opacity(0.1))
                                        .foregroundColor(viewModel.selectedMood == mood ? .white : .primary)
                                        .cornerRadius(20)
                                        .scaleEffect(viewModel.selectedMood == mood ? 1.05 : 1.0)
                                        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedMood)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Interactive Map
                        VStack {
                            Group {
                                if let uiImage = UIImage(named: "city-map") {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .onAppear {
                                            print("✅ Map image loaded successfully: city-map")
                                        }
                                } else {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                        .overlay(
                                            VStack {
                                                Image(systemName: "map.fill")
                                                    .font(.title)
                                                    .foregroundColor(.gray)
                                                Text("Mexico City Map")
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                                Text("(Image not found)")
                                                    .font(.caption2)
                                                    .foregroundColor(.red)
                                            }
                                        )
                                        .onAppear {
                                            print("❌ Map image not found: city-map")
                                        }
                                }
                            }
                            .frame(height: 200)
                            .cornerRadius(12)
                            .clipped()
                            .overlay(
                                // Map overlay with location pins and info
                                VStack {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Image(systemName: "location.fill")
                                                    .foregroundColor(.red)
                                                    .font(.caption)
                                                Text("San Francisco, CA")
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                    .foregroundColor(.white)
                                            }
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.black.opacity(0.7))
                                            .cornerRadius(8)
                                        }
                                        Spacer()
                                        
                                        Button(action: {}) {
                                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                                .foregroundColor(.white)
                                                .font(.caption)
                                                .padding(8)
                                                .background(Color.black.opacity(0.7))
                                                .cornerRadius(8)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    HStack {
                                        Spacer()
                                        VStack(spacing: 8) {
                                            // Mock location pins for recommended places
                                            if !viewModel.recommendedPlaces.isEmpty {
                                                ForEach(Array(viewModel.recommendedPlaces.prefix(3).enumerated()), id: \.element.id) { index, place in
                                                    HStack(spacing: 4) {
                                                        Circle()
                                                            .fill(viewModel.getMoodColor(for: viewModel.selectedMood))
                                                            .frame(width: 8, height: 8)
                                                        Text(place.name)
                                                            .font(.caption2)
                                                            .foregroundColor(.white)
                                                            .lineLimit(1)
                                                    }
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Color.black.opacity(0.7))
                                                    .cornerRadius(6)
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(12)
                            )
                        }
                        .padding(.horizontal)
                        
                        // Category Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(categories, id: \.0) { category in
                                    VStack(spacing: 6) {
                                        Button(action: {
                                            print("📂 Category button tapped: \(category.0)")
                                            selectedCategory = category.0
                                        }) {
                                            Image(systemName: category.1)
                                                .font(.title2)
                                                .foregroundColor(selectedCategory == category.0 ? (viewModel.selectedMood.isEmpty ? .teal : viewModel.getMoodColor(for: viewModel.selectedMood)) : .gray)
                                                .frame(width: 50, height: 50)
                                                .background(selectedCategory == category.0 ? (viewModel.selectedMood.isEmpty ? Color.teal.opacity(0.2) : viewModel.getMoodColor(for: viewModel.selectedMood).opacity(0.2)) : Color.gray.opacity(0.1))
                                                .cornerRadius(25)
                                                .scaleEffect(selectedCategory == category.0 ? 1.1 : 1.0)
                                                .animation(.easeInOut(duration: 0.2), value: selectedCategory)
                                        }
                                        
                                        Text(category.0)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                            .frame(width: 65)
                                            .multilineTextAlignment(.center)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 65)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Current Mood & Recommendations
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    if !viewModel.selectedMood.isEmpty {
                                        HStack {
                                            Text("Exploring:")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                            Image(systemName: viewModel.getMoodIcon(for: viewModel.selectedMood))
                                                .foregroundColor(viewModel.getMoodColor(for: viewModel.selectedMood))
                                            Text(viewModel.selectedMood)
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 2)
                                                .background(viewModel.getMoodColor(for: viewModel.selectedMood).opacity(0.1))
                                                .foregroundColor(viewModel.getMoodColor(for: viewModel.selectedMood))
                                                .cornerRadius(8)
                                        }
                                    }
                                    
                                    Text(viewModel.recommendedPlaces.isEmpty ? "Places to Visit" : 
                                         selectedCategory == "All" ? "Recommendations for \(viewModel.selectedMood) Mood" : 
                                         "\(selectedCategory) Places for \(viewModel.selectedMood) Mood")
                                        .font(.headline)
                                }
                                Spacer()
                                
                                // Clear results button
                                if !viewModel.recommendedPlaces.isEmpty {
                                    Button("Clear") {
                                        viewModel.clearResults()
                                        selectedCategory = "" // Reset category selection
                                    }
                                    .font(.caption)
                                    .foregroundColor(.teal)
                                }
                            }
                            .padding(.horizontal)
                            
                            if viewModel.isLoading {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Loading recommendations for \(viewModel.selectedMood)...")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                            } else if let error = viewModel.errorMessage {
                                VStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.triangle")
                                        .font(.title)
                                        .foregroundColor(.orange)
                                    Text(error)
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .multilineTextAlignment(.center)
                                }
                                .padding()
                            } else if viewModel.recommendedPlaces.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "location.magnifyingglass")
                                        .font(.title)
                                        .foregroundColor(.gray)
                                    Text("Select a mood to explore places!")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                    Text("Tap on a mood above to discover places that match that feeling.")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                            } else if filteredPlaces.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "location.slash")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray.opacity(0.6))
                                    Text("No places found")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                    Text("Try selecting a different category or check back later for more recommendations.")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal)
                                }
                                .padding(.vertical, 40)
                            } else {
                                LazyVStack(spacing: 16) {
                                    ForEach(filteredPlaces) { place in
                                        ExploreRecommendationCard(
                                            place: place,
                                            userLocation: viewModel.currentLocation
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        
                        Spacer(minLength: 100)
                    }
                }
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.clearErrorMessage()
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

}

struct ExploreRecommendationCard: View {
    let place: Place
    let userLocation: CLLocation?
    
    @StateObject private var savedPlacesService = SavedPlacesService.shared
    @State private var showingShareSheet = false
    
    private var distanceText: String {
        guard let userLocation = userLocation else { return "Distance unknown" }
        let distance = userLocation.distance(from: place.location) / 1000 // Convert to km
        return String(format: "%.1fkm", distance)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Place image
            EnhancedAsyncImage(
                url: URL(string: place.imageURL ?? ""),
                width: 80,
                height: 80,
                cornerRadius: 8
            )
            .overlay(
                // Rating overlay
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                            Text(String(format: "%.1f", place.rating))
                                .font(.caption)
                                .foregroundColor(.white)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(8)
                    }
                }
                .padding(4)
            )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(place.category.capitalized)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.teal.opacity(0.1))
                        .foregroundColor(.teal)
                        .cornerRadius(8)
                    
                    if let isOpen = place.isOpen {
                        Text(isOpen ? "Open" : "Closed")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(isOpen ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            .foregroundColor(isOpen ? .green : .red)
                            .cornerRadius(6)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Button(action: {
                            showingShareSheet = true
                        }) {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.gray)
                        }
                        
                        Button(action: {
                            savedPlacesService.togglePlace(place)
                        }) {
                            Image(systemName: savedPlacesService.isPlaceSaved(place) ? "heart.fill" : "heart")
                                .foregroundColor(savedPlacesService.isPlaceSaved(place) ? .red : .gray)
                        }
                    }
                }
                
                Text(place.name)
                    .font(.headline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(distanceText)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(place.address)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
            
            Spacer()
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

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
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
    ExploreView()
}