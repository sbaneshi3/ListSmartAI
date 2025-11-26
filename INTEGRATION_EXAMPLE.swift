// INTEGRATION EXAMPLE - How to integrate biometric auth into your app
// Copy relevant parts to your actual app files

import SwiftUI
import FirebaseCore

// ============================================
// OPTION 1: Add to your main App file
// ============================================

@main
struct ListSmartAIApp: App {
    @StateObject private var biometricService = BiometricAuthService()
    @StateObject private var authService = AuthenticationService()
    @AppStorage("biometricAuthEnabled") private var biometricAuthEnabled = false
    @State private var isUnlocked = false
    
    init() {
        // Initialize Firebase
        FirebaseApp.configure()
        
        // Fetch remote config on app launch
        ConfigManager.shared.fetchConfig { success in
            if success {
                print("✅ Remote config fetched successfully")
            } else {
                print("⚠️ Remote config fetch failed, using defaults")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                // Your main content view
                if authService.isAuthenticated {
                    MainTabView()
                        .environmentObject(authService)
                        .environmentObject(biometricService)
                        .blur(radius: shouldShowLock ? 10 : 0)
                } else {
                    AuthenticationView()
                        .environmentObject(authService)
                }
                
                // Biometric lock overlay (only show if user is authenticated)
                if authService.isAuthenticated && shouldShowLock {
                    BiometricLockView(biometricService: biometricService) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isUnlocked = true
                        }
                    }
                    .transition(.opacity)
                    .zIndex(999)
                }
            }
            .onAppear {
                // Auto-unlock if biometric auth is disabled
                if !biometricAuthEnabled {
                    isUnlocked = true
                }
            }
            .onChange(of: authService.isAuthenticated) { _, newValue in
                if !newValue {
                    // Reset lock when user signs out
                    isUnlocked = false
                }
            }
        }
    }
    
    private var shouldShowLock: Bool {
        return biometricAuthEnabled && !isUnlocked
    }
}

// ============================================
// OPTION 2: Add to your Settings/Profile View
// ============================================

struct SettingsView: View {
    @EnvironmentObject var biometricService: BiometricAuthService
    @EnvironmentObject var authService: AuthenticationService
    
    var body: some View {
        NavigationView {
            List {
                // User Profile Section
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading) {
                            Text(authService.currentUser?.displayName ?? "User")
                                .font(.headline)
                            Text(authService.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Security Section
                Section("Security") {
                    // Biometric Authentication Settings
                    NavigationLink(destination: BiometricSettingsView(biometricService: biometricService)) {
                        HStack {
                            Image(systemName: biometricService.biometricType.icon)
                                .foregroundColor(.blue)
                                .frame(width: 30)
                            Text("Biometric Authentication")
                        }
                    }
                    
                    // Change Password (for email users)
                    if authService.currentUser?.email != nil {
                        NavigationLink(destination: ChangePasswordView()) {
                            HStack {
                                Image(systemName: "key.fill")
                                    .foregroundColor(.orange)
                                    .frame(width: 30)
                                Text("Change Password")
                            }
                        }
                    }
                }
                
                // App Settings Section
                Section("App Settings") {
                    Toggle(isOn: .constant(true)) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(.red)
                                .frame(width: 30)
                            Text("Notifications")
                        }
                    }
                    
                    Toggle(isOn: .constant(true)) {
                        HStack {
                            Image(systemName: "mic.fill")
                                .foregroundColor(.green)
                                .frame(width: 30)
                            Text("Voice Commands")
                        }
                    }
                }
                
                // Account Section
                Section {
                    Button(action: {
                        authService.signOut()
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square.fill")
                                .foregroundColor(.red)
                                .frame(width: 30)
                            Text("Sign Out")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// ============================================
// OPTION 3: Protect Specific Views
// ============================================

struct SensitiveDataView: View {
    @EnvironmentObject var biometricService: BiometricAuthService
    @State private var isAuthenticated = false
    @State private var showingAuthError = false
    @State private var authErrorMessage = ""
    
    var body: some View {
        Group {
            if isAuthenticated {
                // Show sensitive content
                VStack {
                    Text("🔒 Protected Content")
                        .font(.title)
                    Text("This view requires authentication")
                        .foregroundColor(.secondary)
                    
                    // Your sensitive content here
                }
            } else {
                // Show lock screen
                VStack(spacing: 20) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("Authentication Required")
                        .font(.title2)
                    
                    Button(action: authenticate) {
                        HStack {
                            Image(systemName: biometricService.biometricType.icon)
                            Text("Unlock")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                }
            }
        }
        .alert("Authentication Failed", isPresented: $showingAuthError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(authErrorMessage)
        }
    }
    
    private func authenticate() {
        biometricService.authenticate(reason: "Access sensitive data") { result in
            switch result {
            case .success:
                withAnimation {
                    isAuthenticated = true
                }
            case .failure(let error):
                authErrorMessage = error.errorDescription ?? "Unknown error"
                showingAuthError = true
            }
        }
    }
}

// ============================================
// USAGE EXAMPLES
// ============================================

// Example 1: Check if biometric is available
func checkBiometricAvailability() {
    let service = BiometricAuthService()
    
    if service.isBiometricAvailable() {
        print("✅ Biometric available: \(service.biometricType.displayName)")
    } else {
        print("❌ Biometric not available")
    }
}

// Example 2: Authenticate before sensitive action
func performSensitiveAction(biometricService: BiometricAuthService) {
    biometricService.authenticate(reason: "Confirm deletion") { result in
        switch result {
        case .success:
            // Perform the action
            print("✅ Authenticated - proceeding with action")
        case .failure(let error):
            print("❌ Authentication failed: \(error.errorDescription ?? "")")
        }
    }
}

// Example 3: Get API key securely
func fetchRecipes() {
    let apiKey = ConfigManager.shared.spoonacularAPIKey
    
    if !apiKey.isEmpty {
        print("✅ Using API key from secure config")
        // Make API call
    } else {
        print("⚠️ API key not configured")
    }
}

// Example 4: Check feature flags
func checkFeatureFlags() {
    if ConfigManager.shared.isBiometricAuthEnabled {
        print("✅ Biometric auth is enabled")
    }
    
    if ConfigManager.shared.isVoiceInputEnabled {
        print("✅ Voice input is enabled")
    }
    
    let maxLists = ConfigManager.shared.maxListsFreeTier
    print("📊 Max lists for free tier: \(maxLists)")
}
