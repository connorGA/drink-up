import SwiftUI
import UserNotifications

class UserManager: ObservableObject {
    @Published var userCode: String = ""
    @Published var friendCode: String? = nil
    @Published var isButtonPressed: Bool = false
    
    private let userCodeKey = "user_code"
    private let friendCodeKey = "friend_code"
    
    init() {
        requestNotificationPermission()
    }
    
    func initializeUser() {
        if let savedUserCode = UserDefaults.standard.string(forKey: userCodeKey) {
            userCode = savedUserCode
        } else {
            userCode = generateUserCode()
            UserDefaults.standard.set(userCode, forKey: userCodeKey)
        }
        
        friendCode = UserDefaults.standard.string(forKey: friendCodeKey)
    }
    
    private func generateUserCode() -> String {
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in characters.randomElement()! })
    }
    
    func connectToFriend(friendCode: String) {
        self.friendCode = friendCode
        UserDefaults.standard.set(friendCode, forKey: friendCodeKey)
    }
    
    func disconnectFriend() {
        friendCode = nil
        UserDefaults.standard.removeObject(forKey: friendCodeKey)
    }
    
    func sendDrinkReminder() {
        guard friendCode != nil else { 
            print("No friend connected")
            return 
        }
        
        let content = UNMutableNotificationContent()
        content.title = "💧 Drink Water!"
        content.body = "Your friend \(friendCode!) is reminding you to stay hydrated!"
        content.sound = .default
        content.badge = 1
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Notification error: \(error)")
            } else {
                print("Drink Water!")
            }
        }
    }
    
    func animateButtonPress() {
        isButtonPressed = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.isButtonPressed = false
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
}
