import GoogleSignIn
import SwiftUI

@main
struct MODTUBEApp: App {
    @StateObject private var googleAuth = GoogleAuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(googleAuth)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
                .onAppear {
                    googleAuth.restorePreviousSignIn()
                }
                .preferredColorScheme(.dark)
        }
    }
}
