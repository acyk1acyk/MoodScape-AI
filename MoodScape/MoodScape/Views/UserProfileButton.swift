import SwiftUI

struct UserProfileButton: View {
    @StateObject private var userProfileService = UserProfileService.shared
    @State private var showingProfile = false
    
    var body: some View {
        Button(action: {
            showingProfile = true
        }) {
            ZStack {
                if let profileImage = userProfileService.userProfile.profileImage {
                    // Custom profile image
                    Image(uiImage: profileImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 32, height: 32)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(userProfileService.userProfile.profileColor.color, lineWidth: 2)
                        )
                } else {
                    // Icon-based profile
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    userProfileService.userProfile.profileColor.color,
                                    userProfileService.userProfile.profileColor.color.opacity(0.7)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                        .overlay(
                            Image(systemName: userProfileService.userProfile.profileIcon)
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                        )
                }
            }
        }
        .sheet(isPresented: $showingProfile) {
            ProfileView()
        }
    }
}

#Preview {
    UserProfileButton()
}