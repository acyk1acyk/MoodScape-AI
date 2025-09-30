import SwiftUI
import CoreLocation

struct HomeView: View {
    @EnvironmentObject var viewModel: HomeViewModel
    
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
                .padding(.bottom, 8)
                
                ScrollView {
                    VStack(spacing: 13) {
                        // Drawing Canvas
                        DrawingCanvasView(onAnalyzeMood: { drawingPaths in
                            Task {
                                await viewModel.analyzeDrawingAndFetchRecommendations(paths: drawingPaths)
                            }
                        })
                        .frame(height: 400)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: .gray.opacity(0.1), radius: 5, x: 0, y: 2)
                        .padding(.horizontal)
                        
                        // Current Mood Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(viewModel.detectedMood.isEmpty ? "Draw something to detect your mood" : "Mood Analysis")
                                        .font(.headline)
                                    
                                    if !viewModel.detectedMood.isEmpty && !viewModel.isAnalyzing {
                                        HStack {
                                            Text("Current Mood:")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                            Image(systemName: viewModel.getMoodIcon(for: viewModel.detectedMood))
                                                .foregroundColor(viewModel.getMoodColor(for: viewModel.detectedMood))
                                                .font(.caption)
                                            Text(viewModel.detectedMood.capitalized)
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 2)
                                                .background(viewModel.getMoodColor(for: viewModel.detectedMood).opacity(0.1))
                                                .foregroundColor(viewModel.getMoodColor(for: viewModel.detectedMood))
                                                .cornerRadius(8)
                                        }
                                    } else if viewModel.isAnalyzing {
                                        HStack {
                                            Text("Analyzing mood...")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                            ProgressView()
                                                .scaleEffect(0.8)
                                        }
                                    }
                                }
                                
                                Spacer()
                                
                                if !viewModel.detectedMood.isEmpty && !viewModel.isAnalyzing {
                                    NavigationLink(destination: 
                                        Group {
                                            if let profile = viewModel.lastAnalysisProfile {
                                                MoodAnalysisDetailView(
                                                    detectedMood: viewModel.detectedMood,
                                                    drawingPaths: viewModel.lastDrawingPaths,
                                                    analysisProfile: profile
                                                )
                                            } else {
                                                Text("Analysis data not available")
                                            }
                                        }
                                    ) {
                                        Text("View Details")
                                            .font(.caption)
                                            .foregroundColor(.teal)
                                    }
                                    .padding(.trailing, 4)
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            // Error message if analysis failed
                            if let error = viewModel.analysisError {
                                Text(error)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .padding(.horizontal, 20)
                            }
                        }
                        
                        // Place Recommendations
                        VStack(alignment: .leading, spacing: 7) {
                            HStack {
                                Text("Places to Visit")
                                    .font(.headline)
                                    .padding(.leading, 4)
                                
                                Spacer()
                                
                                NavigationLink(destination: 
                                    AllRecommendationsView(
                                        detectedMood: viewModel.detectedMood,
                                        places: viewModel.recommendedPlaces,
                                        userLocation: viewModel.currentLocation
                                    )
                                ) {
                                    Text("View All")
                                        .font(.caption)
                                        .foregroundColor(.teal)
                                }
                                .padding(.trailing, 4)
                            }
                            .padding(.horizontal, 16)
                            
                            if viewModel.isLoading {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Loading place recommendations...")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                            } else if viewModel.recommendedPlaces.isEmpty && !viewModel.isAnalyzing {
                                VStack(spacing: 12) {
                                    Image(systemName: "location.magnifyingglass")
                                        .font(.title)
                                        .foregroundColor(.gray)
                                    Text("Draw your mood for AI-powered personalized\nplace discoveries!")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                            } else if viewModel.isAnalyzing {
                                HStack {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Analyzing your mood...")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(alignment: .top, spacing: 16) {
                                        ForEach(viewModel.recommendedPlaces) { place in
                                            PlaceRecommendationCard(
                                                place: place,
                                                userLocation: CLLocation(latitude: 37.7749, longitude: -122.4194)
                                            )
                                        }
                                    }
                                    .padding(.horizontal)
                                }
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

struct PlaceRecommendationCard: View {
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
        VStack(alignment: .leading, spacing: 8) {
            // Place image
            EnhancedAsyncImage(
                url: URL(string: place.imageURL ?? ""),
                width: 160,
                height: 100,
                cornerRadius: 8
            )
            .alignmentGuide(.top) { _ in 0 }
            .overlay(
                // Top right buttons
                VStack {
                    HStack {
                        Spacer()
                        
                        VStack(spacing: 4) {
                            Button(action: {
                                showingShareSheet = true
                            }) {
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundColor(.white)
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(6)
                            }
                            
                            Button(action: {
                                savedPlacesService.togglePlace(place)
                            }) {
                                Image(systemName: savedPlacesService.isPlaceSaved(place) ? "heart.fill" : "heart")
                                    .foregroundColor(savedPlacesService.isPlaceSaved(place) ? .red : .white)
                                    .font(.caption)
                                    .padding(6)
                                    .background(Color.black.opacity(0.6))
                                    .cornerRadius(6)
                            }
                        }
                    }
                    Spacer()
                }
                .padding(8)
            )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.headline)
                    .fontWeight(.medium)
                    .lineLimit(2)
                
                HStack {
                    Text(place.category.capitalized)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Opening status
                    if let isOpen = place.isOpen {
                        Text(isOpen ? "Open" : "Closed")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(isOpen ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            .foregroundColor(isOpen ? .green : .red)
                            .cornerRadius(4)
                    }
                }
                
                HStack {
                    Text(distanceText)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .font(.caption)
                        Text(String(format: "%.1f", place.rating))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .frame(width: 160)
        .sheet(isPresented: $showingShareSheet) {
            HomeShareSheet(place: place)
        }
    }
}

// MARK: - Share Sheet
struct HomeShareSheet: UIViewControllerRepresentable {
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
    HomeView()
        .environmentObject(HomeViewModel())
}