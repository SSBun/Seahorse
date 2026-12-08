#if os(macOS)
import FirebaseAuth
import FirebaseCore
import SwiftUI

struct FirebaseSyncSettingsView: View {
    @State private var auth: Auth?
    @State private var account: String?
    @State private var email = ""
    @State private var password = ""
    @State private var isWorking = false
    @State private var errorMessage: LocalizedMessage?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Firebase Bookmark Sync")
                .font(.system(size: 13, weight: .semibold))

            if let auth {
                if let account {
                    Text(account)
                    Button("Sign Out") {
                        do {
                            try auth.signOut()
                            self.account = nil
                            errorMessage = nil
                        } catch {
                            errorMessage = LocalizedMessage(error)
                        }
                    }
                } else {
                    TextField("Email", text: $email)
                    SecureField("Password", text: $password)
                    Button("Sign In") {
                        Task { await signIn(using: auth) }
                    }
                    .disabled(isWorking || email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || password.isEmpty)
                }
            } else {
                Text("Firebase is unavailable in this build.")
                    .foregroundStyle(.secondary)
            }

            if let errorMessage {
                LocalizedMessageText(errorMessage)
                    .foregroundStyle(.red)
            }
        }
        .task {
            if FirebaseApp.app() == nil,
               let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
               let options = FirebaseOptions(contentsOfFile: path),
               options.projectID == "seahorse-289b2",
               options.bundleID == Bundle.main.bundleIdentifier {
                FirebaseApp.configure(options: options)
            }
            guard FirebaseApp.app() != nil else { return }
            let auth = Auth.auth()
            self.auth = auth
            account = auth.currentUser.map { $0.email ?? $0.uid }
        }
    }

    @MainActor
    private func signIn(using auth: Auth) async {
        guard !isWorking else { return }
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            let result = try await auth.signIn(withEmail: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
            account = result.user.email ?? result.user.uid
            password = ""
        } catch {
            errorMessage = LocalizedMessage(error)
        }
    }
}
#endif
