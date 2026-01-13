import Foundation
import Combine
import Supabase

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoggedIn = false
    @Published var errorMessage: String?
    @Published var shouldSwitchToLogin = false
    @Published var showResetPassword = false
    @Published var resetPasswordSuccess = false
    
    // User profile properties
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var avatarURL: String?
    @Published var currentUser: User?

    private var authTask: Task<Void, Never>?

    init() {
        listenToAuthChanges()
        Task {
            await loadUserProfile()
        }
    }

    func listenToAuthChanges() {
        authTask = Task {
            for await state in client.auth.authStateChanges {
                switch state.event {
                case .signedIn:
                    print("✅ Signed in")
                    isLoggedIn = true
                    await loadUserProfile()

                case .signedOut:
                    print("🚪 Signed out")
                    isLoggedIn = false
                    userName = ""
                    userEmail = ""
                    avatarURL = nil
                    currentUser = nil

                case .initialSession:
                    if let session = state.session, !session.isExpired {
                        print("🔁 Restored session")
                        isLoggedIn = true
                        await loadUserProfile()
                    }

                default:
                    break
                }
            }
        }
    }

    func signUp() async {
        errorMessage = nil
        shouldSwitchToLogin = false
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password"
            return
        }
        
        // Store credentials for auto-login
        let signUpEmail = email
        let signUpPassword = password
        
        do {
            let response = try await client.auth.signUp(
                email: signUpEmail,
                password: signUpPassword
            )
            
            // If user is automatically signed in (email confirmation disabled)
            if response.session != nil {
                print("✅ Sign up successful, user signed in automatically")
                // Clear inputs
                email = ""
                password = ""
                // authStateChanges will handle isLoggedIn
            } else {
                // Try to sign in immediately after signup (even if email confirmation is required)
                // This works if email confirmation is disabled in Supabase settings
                do {
                    _ = try await client.auth.signIn(
                        email: signUpEmail,
                        password: signUpPassword
                    )
                    print("✅ Sign up successful, auto-logged in")
                    // Clear inputs
                    email = ""
                    password = ""
                    // authStateChanges will handle isLoggedIn
                } catch {
                    // If auto-login fails, clear inputs and show message
                    email = ""
                    password = ""
                    errorMessage = "Account created! Please check your email and click the confirmation link, then you can log in."
                    shouldSwitchToLogin = true
                    print("⚠️ Sign up successful but auto-login failed: \(error.localizedDescription)")
                }
            }
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Sign up error: \(error.localizedDescription)")
        }
    }

    func login() async {
        errorMessage = nil
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password"
            return
        }
        do {
            _ = try await client.auth.signIn(
                email: email,
                password: password
            )
            print("✅ Login successful")
            // Clear inputs after successful login
            email = ""
            password = ""
            // authStateChanges will handle isLoggedIn update
        } catch {
            let errorDescription = error.localizedDescription
            // Provide more helpful error message for email confirmation
            if errorDescription.contains("Email not confirmed") || errorDescription.contains("email_not_confirmed") || errorDescription.lowercased().contains("email_not_confirmed") {
                errorMessage = "⚠️ Email not confirmed!\n\nPlease check your email inbox (and spam folder) for the confirmation link from Supabase and click it to verify your account.\n\nFor development: You can disable email confirmation in Supabase Dashboard → Authentication → Settings → Email → Disable 'Confirm email'"
            } else {
                errorMessage = errorDescription
            }
            print("❌ Login error: \(errorDescription)")
        }
    }

    func logout() async {
        try? await client.auth.signOut()
    }
    
    func checkSession() async {
        do {
            let session = try await client.auth.session
            if !session.isExpired {
                isLoggedIn = true
                print("✅ Session restored")
                await loadUserProfile()
            } else {
                isLoggedIn = false
            }
        } catch {
            // No active session
            isLoggedIn = false
            print("ℹ️ No active session")
        }
    }
    
    func loadUserProfile() async {
        do {
            let user = try await client.auth.user()
            currentUser = user
            userEmail = user.email ?? ""
            
            // Get user metadata for name and avatar
            let metadata = user.userMetadata
            
            // Extract name from metadata - AnyJSON can be converted to String
            if let fullNameValue = metadata["full_name"] {
                if case .string(let name) = fullNameValue {
                    userName = name
                } else {
                    userName = String(describing: fullNameValue).replacingOccurrences(of: "\"", with: "")
                }
            } else if let nameValue = metadata["name"] {
                if case .string(let name) = nameValue {
                    userName = name
                } else {
                    userName = String(describing: nameValue).replacingOccurrences(of: "\"", with: "")
                }
            } else {
                userName = userEmail.components(separatedBy: "@").first?.capitalized ?? "User"
            }
            
            // Extract avatar URL from metadata
            if let avatarValue = metadata["avatar_url"] {
                if case .string(let url) = avatarValue {
                    avatarURL = url
                } else {
                    let urlString = String(describing: avatarValue).replacingOccurrences(of: "\"", with: "")
                    avatarURL = urlString.isEmpty ? nil : urlString
                }
            }
            
            print("✅ User profile loaded: \(userName)")
        } catch {
            print("❌ Error loading user profile: \(error.localizedDescription)")
        }
    }
    
    func updateProfile(name: String, avatarURL: String?) async {
        errorMessage = nil
        do {
            var metadata: [String: Any] = [:]
            if !name.isEmpty {
                metadata["full_name"] = name
            }
            if let avatarURL = avatarURL {
                metadata["avatar_url"] = avatarURL
            }
            
            let updatedUser = try await client.auth.update(user: UserAttributes(data: metadata as? [String : AnyJSON]))
            currentUser = updatedUser
            userName = name.isEmpty ? userName : name
            self.avatarURL = avatarURL
            
            print("✅ Profile updated successfully")
            errorMessage = "Profile updated successfully!"
        } catch {
            errorMessage = "Failed to update profile: \(error.localizedDescription)"
            print("❌ Error updating profile: \(error.localizedDescription)")
        }
    }
    
    func resetPassword() async {
        errorMessage = nil
        resetPasswordSuccess = false
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            return
        }
        do {
            // For mobile apps, we can use a custom URL scheme or let Supabase handle it
            // The redirectTo URL should be configured in Supabase dashboard
            try await client.auth.resetPasswordForEmail(
                email,
                redirectTo: URL(string: "brewapps://reset-password")
            )
            resetPasswordSuccess = true
            errorMessage = "Password reset email sent! Please check your email inbox (and spam folder) for the reset link."
            print("✅ Password reset email sent to \(email)")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Reset password error: \(error.localizedDescription)")
        }
    }
}

