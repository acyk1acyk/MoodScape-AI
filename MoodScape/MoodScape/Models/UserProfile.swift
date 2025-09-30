import Foundation
import SwiftUI
import Combine

struct UserProfile: Codable {
    var name: String
    var bio: String
    var profileIcon: String
    var profileColor: ProfileColor
    var joinDate: Date
    var customProfileImageData: Data?
    
    init(name: String = "MoodScape User", 
         bio: String = "Express mood through art, connect the world through emotions",
         profileIcon: String = "person.fill",
         profileColor: ProfileColor = .teal,
         joinDate: Date = Date(),
         customProfileImageData: Data? = nil) {
        self.name = name
        self.bio = bio
        self.profileIcon = profileIcon
        self.profileColor = profileColor
        self.joinDate = joinDate
        self.customProfileImageData = customProfileImageData
    }
    
    var hasCustomImage: Bool {
        return customProfileImageData != nil
    }
    
    var profileImage: UIImage? {
        guard let imageData = customProfileImageData else { return nil }
        return UIImage(data: imageData)
    }
}

enum ProfileColor: String, CaseIterable, Codable {
    case teal = "teal"
    case blue = "blue"
    case purple = "purple"
    case pink = "pink"
    case red = "red"
    case orange = "orange"
    case yellow = "yellow"
    case green = "green"
    case indigo = "indigo"
    case mint = "mint"
    
    var color: Color {
        switch self {
        case .teal: return .teal
        case .blue: return .blue
        case .purple: return .purple
        case .pink: return .pink
        case .red: return .red
        case .orange: return .orange
        case .yellow: return .yellow
        case .green: return .green
        case .indigo: return .indigo
        case .mint: return .mint
        }
    }
    
    var displayName: String {
        return rawValue.capitalized
    }
}

// Service to manage user profile
class UserProfileService: ObservableObject {
    static let shared = UserProfileService()
    
    @Published var userProfile: UserProfile
    
    private let userDefaults = UserDefaults.standard
    private let profileKey = "UserProfile"
    
    private init() {
        if let data = userDefaults.data(forKey: profileKey),
           let profile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.userProfile = profile
        } else {
            self.userProfile = UserProfile()
        }
    }
    
    func updateProfile(_ profile: UserProfile) {
        self.userProfile = profile
        saveProfile()
    }
    
    func updateName(_ name: String) {
        userProfile.name = name
        saveProfile()
    }
    
    func updateBio(_ bio: String) {
        userProfile.bio = bio
        saveProfile()
    }
    
    func updateIcon(_ icon: String) {
        userProfile.profileIcon = icon
        saveProfile()
    }
    
    func updateColor(_ color: ProfileColor) {
        userProfile.profileColor = color
        saveProfile()
    }
    
    func updateProfileImage(_ image: UIImage?) {
        if let image = image {
            // Resize image to reasonable size for storage
            let resizedImage = resizeImage(image, targetSize: CGSize(width: 300, height: 300))
            userProfile.customProfileImageData = resizedImage.jpegData(compressionQuality: 0.8)
        } else {
            userProfile.customProfileImageData = nil
        }
        saveProfile()
    }
    
    private func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let size = image.size
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let ratio = min(widthRatio, heightRatio)
        
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
        let rect = CGRect(origin: .zero, size: newSize)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: rect)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage ?? image
    }
    
    private func saveProfile() {
        if let data = try? JSONEncoder().encode(userProfile) {
            userDefaults.set(data, forKey: profileKey)
        }
    }
}