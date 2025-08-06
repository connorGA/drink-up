import SwiftUI

struct ConnectView: View {
    @ObservedObject var userManager: UserManager
    @Environment(\.dismiss) private var dismiss
    @State private var friendCodeInput: String = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                VStack(spacing: 15) {
                    Text("Your Code")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text(userManager.userCode)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .onTapGesture {
                            UIPasteboard.general.string = userManager.userCode
                            showingAlert = true
                            alertMessage = "Code copied to clipboard!"
                        }
                    
                    Text("Tap to copy")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Divider()
                
                VStack(spacing: 15) {
                    Text("Connect to Friend")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter friend's code", text: $friendCodeInput)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textCase(.uppercase)
                        .autocorrectionDisabled()
                        .onChange(of: friendCodeInput) { newValue in
                            friendCodeInput = String(newValue.prefix(6)).uppercased()
                        }
                    
                    Button("Connect") {
                        if friendCodeInput.count == 6 {
                            userManager.connectToFriend(friendCode: friendCodeInput)
                            showingAlert = true
                            alertMessage = "Connected to \(friendCodeInput)!"
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                dismiss()
                            }
                        } else {
                            showingAlert = true
                            alertMessage = "Please enter a valid 6-character code"
                        }
                    }
                    .disabled(friendCodeInput.count != 6)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(friendCodeInput.count == 6 ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                if userManager.friendCode != nil {
                    Divider()
                    
                    VStack(spacing: 15) {
                        Text("Currently connected to: \(userManager.friendCode!)")
                            .foregroundColor(.green)
                            .font(.subheadline)
                        
                        Button("Disconnect") {
                            userManager.disconnectFriend()
                            showingAlert = true
                            alertMessage = "Disconnected successfully"
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Connect")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .alert("Info", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
}