import Foundation
import Combine

class LocalizationService: ObservableObject {
    static let shared = LocalizationService()
    
    @Published var currentLanguage: AppLanguage = .english
    
    private init() {
        // Load saved language preference
        let languageString = UserDefaults.standard.string(forKey: "selectedLanguage") ?? AppLanguage.english.rawValue
        self.currentLanguage = AppLanguage(rawValue: languageString) ?? .english
        
        // Listen for language changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageChanged),
            name: .languageChanged,
            object: nil
        )
    }
    
    @objc private func languageChanged(_ notification: Notification) {
        if let newLanguage = notification.object as? AppLanguage {
            DispatchQueue.main.async {
                self.currentLanguage = newLanguage
            }
        }
    }
    
    func localizedString(key: String) -> String {
        return LocalizedStrings.getString(key: key, language: currentLanguage)
    }
}

struct LocalizedStrings {
    static func getString(key: String, language: AppLanguage) -> String {
        switch language {
        case .english:
            return englishStrings[key] ?? key
        case .chineseTraditional:
            return traditionalChineseStrings[key] ?? englishStrings[key] ?? key
        case .chineseSimplified:
            return simplifiedChineseStrings[key] ?? englishStrings[key] ?? key
        }
    }
    
    private static let englishStrings: [String: String] = [
        // Profile View
        "profile": "Profile",
        "edit_profile": "Edit Profile",
        "premium_active": "Premium Active",
        "premium_active_desc": "Enjoy unlimited access to all premium features",
        "upgrade_to_premium": "Upgrade to Premium",
        "upgrade_desc": "Unlock unlimited drawings, advanced analysis, and premium features",
        "view_plans": "View Plans",
        "mood_records": "Mood Records",
        "saved_places": "Saved Places",
        "shares": "Shares",
        "my_mood_diary": "My Mood Diary",
        "my_creations": "My Creations",
        "language": "Language",
        "dark_mode": "Dark Mode",
        "privacy_settings": "Privacy Settings",
        "notification_settings": "Notification Settings",
        "restore_purchases": "Restore Purchases",
        "help_feedback": "Help & Feedback",
        "about_moodscape": "About MoodScape AI",
        
        // Common
        "done": "Done",
        "cancel": "Cancel",
        "delete": "Delete",
        "share": "Share"
    ]
    
    private static let traditionalChineseStrings: [String: String] = [
        // Profile View
        "profile": "個人檔案",
        "edit_profile": "編輯個人檔案",
        "premium_active": "高級版已啟用",
        "premium_active_desc": "享受所有高級功能的無限制存取",
        "upgrade_to_premium": "升級至高級版",
        "upgrade_desc": "解鎖無限繪圖、進階分析和高級功能",
        "view_plans": "查看方案",
        "mood_records": "心情記錄",
        "saved_places": "已儲存地點",
        "shares": "分享",
        "my_mood_diary": "我的心情日記",
        "my_creations": "我的創作",
        "language": "語言",
        "dark_mode": "深色模式",
        "privacy_settings": "隱私設定",
        "notification_settings": "通知設定",
        "restore_purchases": "恢復購買",
        "help_feedback": "幫助與回饋",
        "about_moodscape": "關於 MoodScape AI",
        
        // Common
        "done": "完成",
        "cancel": "取消",
        "delete": "刪除",
        "share": "分享"
    ]
    
    private static let simplifiedChineseStrings: [String: String] = [
        // Profile View
        "profile": "个人资料",
        "edit_profile": "编辑个人资料",
        "premium_active": "高级版已启用",
        "premium_active_desc": "享受所有高级功能的无限制访问",
        "upgrade_to_premium": "升级至高级版",
        "upgrade_desc": "解锁无限绘图、高级分析和高级功能",
        "view_plans": "查看方案",
        "mood_records": "心情记录",
        "saved_places": "已保存地点",
        "shares": "分享",
        "my_mood_diary": "我的心情日记",
        "my_creations": "我的创作",
        "language": "语言",
        "dark_mode": "深色模式",
        "privacy_settings": "隐私设置",
        "notification_settings": "通知设置",
        "restore_purchases": "恢复购买",
        "help_feedback": "帮助与反馈",
        "about_moodscape": "关于 MoodScape AI",
        
        // Common
        "done": "完成",
        "cancel": "取消",
        "delete": "删除",
        "share": "分享"
    ]
}