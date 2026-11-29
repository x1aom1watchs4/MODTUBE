import Foundation

enum YouTubeAPIConfig {
    /// Injected at build time from the YOUTUBE_API_KEY GitHub Actions secret.
    /// Do not commit a real API key to the repository.
    static var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "YouTubeAPIKey") as? String ?? ""
    }

    static var isConfigured: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
