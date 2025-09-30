import SwiftUI
import Combine

enum AppLanguage: String, CaseIterable {
    case english = "en"
    case chineseTraditional = "zh-Hant"
    case chineseSimplified = "zh-Hans"
    
    var displayName: String {
        switch self {
        case .english:
            return "English"
        case .chineseTraditional:
            return "繁體中文"
        case .chineseSimplified:
            return "简体中文"
        }
    }
    

}

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    @Published var selectedLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(selectedLanguage.rawValue, forKey: "selectedLanguage")
            applyLanguageChange()
        }
    }
    
    private init() {
        self.isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
        
        let languageString = UserDefaults.standard.string(forKey: "selectedLanguage") ?? AppLanguage.english.rawValue
        self.selectedLanguage = AppLanguage(rawValue: languageString) ?? .english
    }
    
    var colorScheme: ColorScheme? {
        return isDarkMode ? .dark : .light
    }
    
    private func applyLanguageChange() {
        // Set the app's language preference
        UserDefaults.standard.set([selectedLanguage.rawValue], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()
        
        // Post notification for immediate UI updates
        NotificationCenter.default.post(name: .languageChanged, object: selectedLanguage)
    }
}

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}