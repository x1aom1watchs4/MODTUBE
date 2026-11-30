import Combine
import Foundation
import GoogleSignIn
import UIKit

@MainActor
final class GoogleAuthManager: ObservableObject {
    static let youtubeScope = "https://www.googleapis.com/auth/youtube.force-ssl"

    @Published private(set) var email: String?
    @Published private(set) var displayName: String?
    @Published private(set) var isBusy = false
    @Published var errorMessage: String?

    var isSignedIn: Bool { GIDSignIn.sharedInstance.currentUser != nil }

    func restorePreviousSignIn() {
        GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
            guard let self else { return }
            if let error {
                self.errorMessage = error.localizedDescription
                return
            }
            guard let user else { return }
            self.updateProfile(user)
        }
    }

    func signIn() {
        guard let presenter = UIApplication.shared.modtubeRootViewController else {
            errorMessage = "Не удалось открыть окно входа. Закрой и снова открой приложение."
            return
        }

        isBusy = true
        errorMessage = nil
        GIDSignIn.sharedInstance.signIn(withPresenting: presenter) { [weak self] result, error in
            guard let self else { return }
            if let error {
                self.isBusy = false
                self.errorMessage = error.localizedDescription
                return
            }
            guard let user = result?.user else {
                self.isBusy = false
                self.errorMessage = "Google не вернул данные аккаунта."
                return
            }

            // Skip incremental consent when this scope is already granted.
            if user.grantedScopes?.contains(Self.youtubeScope) == true {
                self.isBusy = false
                self.updateProfile(user)
                return
            }

            user.addScopes([Self.youtubeScope], presenting: presenter) { [weak self] scopeResult, scopeError in
                guard let self else { return }
                self.isBusy = false
                let authorizedUser = scopeResult?.user ?? GIDSignIn.sharedInstance.currentUser
                if let authorizedUser, authorizedUser.grantedScopes?.contains(Self.youtubeScope) == true {
                    self.errorMessage = nil
                    self.updateProfile(authorizedUser)
                    return
                }
                if let scopeError {
                    self.errorMessage = "Google не предоставил разрешение YouTube: \(scopeError.localizedDescription)"
                } else {
                    self.errorMessage = "Разрешение YouTube не предоставлено. Без него лайки и комментарии недоступны."
                }
            }
        }
    }
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        email = nil
        displayName = nil
        errorMessage = nil
    }

    func accessToken() async throws -> String {
        guard let user = GIDSignIn.sharedInstance.currentUser else {
            throw GoogleAuthError.notSignedIn
        }
        guard user.grantedScopes?.contains(Self.youtubeScope) == true else {
            throw GoogleAuthError.missingYouTubePermission
        }
        return try await withCheckedThrowingContinuation { continuation in
            user.refreshTokensIfNeeded { refreshedUser, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let refreshedUser, refreshedUser.grantedScopes?.contains(Self.youtubeScope) == true, !refreshedUser.accessToken.tokenString.isEmpty {
                    continuation.resume(returning: refreshedUser.accessToken.tokenString)
                } else {
                    continuation.resume(throwing: GoogleAuthError.missingYouTubePermission)
                }
            }
        }
    }

    private func updateProfile(_ user: GIDGoogleUser) {
        email = user.profile?.email
        displayName = user.profile?.name
    }
}

enum GoogleAuthError: LocalizedError {
    case notSignedIn
    case missingToken
    case missingYouTubePermission

    var errorDescription: String? {
        switch self {
        case .notSignedIn: return "Сначала войди через Google в настройках."
        case .missingToken: return "Не удалось получить токен Google. Попробуй войти снова."
        case .missingYouTubePermission: return "У аккаунта нет разрешения YouTube. Открой настройки и войди через Google ещё раз, подтвердив доступ к YouTube."
        }
    }
}

private extension UIApplication {
    var modtubeRootViewController: UIViewController? {
        connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .windows.first { $0.isKeyWindow }?
            .rootViewController
    }
}
