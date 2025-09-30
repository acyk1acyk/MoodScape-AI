import SwiftUI

struct ContentView: View {
    @State private var homeViewModel: HomeViewModel?
    @EnvironmentObject private var revenueCatService: RevenueCatService
    @State private var isAppReady = false
    
    var body: some View {
        Group {
            if isAppReady {
                TabView {
                    Group {
                        if let homeViewModel = homeViewModel {
                            HomeView()
                                .environmentObject(homeViewModel)
                        } else {
                            VStack {
                                Text("Loading Drawing Canvas...")
                                ProgressView()
                            }
                        }
                    }
                    .tabItem {
                        Image(systemName: "paintbrush.fill")
                        Text("Draw")
                    }
                    
                    ExploreView()
                        .tabItem {
                            Image(systemName: "location.fill")
                            Text("Explore")
                        }
                    
                    HistoryView()
                        .environmentObject(revenueCatService)
                        .tabItem {
                            Image(systemName: "clock.fill")
                            Text("History")
                        }
                    
                    ProfileView()
                        .tabItem {
                            Image(systemName: "person.fill")
                            Text("Me")
                        }
                }
                .accentColor(.teal)
            } else {
                // Show immediate loading screen to prevent white screen
                VStack(spacing: 20) {
                    Image("AppLogo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                        .onAppear {
                            print("🖼️ Loading AppLogo image")
                        }
                    
                    Text("MoodScape AI")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Preparing Your Mood Canvas...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    ProgressView()
                        .scaleEffect(1.2)
                        .tint(.teal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
        }
        .onAppear {
            // SUBMISSION MODE: Initialize immediately for fast startup
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                let viewModel = HomeViewModel()
                self.homeViewModel = viewModel
                self.isAppReady = true
                print("🚀 SUBMISSION MODE: App ready instantly")
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(RevenueCatService.shared)
        .environmentObject(AppSettings.shared)
        .environmentObject(LocalizationService.shared)
}
