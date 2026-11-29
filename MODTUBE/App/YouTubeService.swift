import Foundation

struct YouTubeVideo: Identifiable, Decodable {
    let id: String
    let title: String
    let channelTitle: String
    let thumbnailURL: URL?

    enum CodingKeys: String, CodingKey { case id, snippet }
    enum IDKeys: String, CodingKey { case videoId }
    enum SnippetKeys: String, CodingKey { case title, channelTitle, thumbnails }
    enum ThumbnailKeys: String, CodingKey { case high, medium, defaultThumbnail = "default" }
    enum ThumbnailURLKeys: String, CodingKey { case url }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let idContainer = try container.nestedContainer(keyedBy: IDKeys.self, forKey: .id)
        id = try idContainer.decode(String.self, forKey: .videoId)
        let snippet = try container.nestedContainer(keyedBy: SnippetKeys.self, forKey: .snippet)
        title = try snippet.decode(String.self, forKey: .title)
        channelTitle = try snippet.decode(String.self, forKey: .channelTitle)
        let thumbs = try snippet.nestedContainer(keyedBy: ThumbnailKeys.self, forKey: .thumbnails)
        let chosen = (try? thumbs.nestedContainer(keyedBy: ThumbnailURLKeys.self, forKey: .high))
            ?? (try? thumbs.nestedContainer(keyedBy: ThumbnailURLKeys.self, forKey: .medium))
            ?? (try? thumbs.nestedContainer(keyedBy: ThumbnailURLKeys.self, forKey: .defaultThumbnail))
        thumbnailURL = try chosen?.decode(URL.self, forKey: .url)
    }
}

struct YouTubeComment: Identifiable {
    let id: String
    let author: String
    let text: String
}

enum YouTubeServiceError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case api(String)
    var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "Не настроен YouTube API-ключ. Добавь YOUTUBE_API_KEY в GitHub Secrets и пересобери приложение."
        case .invalidResponse: return "YouTube вернул некорректный ответ. Попробуй ещё раз."
        case .api(let message): return message
        }
    }
}

final class YouTubeService {
    static let shared = YouTubeService()
    private init() {}

    func search(_ query: String) async throws -> [YouTubeVideo] {
        guard YouTubeAPIConfig.isConfigured else { throw YouTubeServiceError.missingAPIKey }
        var components = URLComponents(string: "https://www.googleapis.com/youtube/v3/search")!
        components.queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "maxResults", value: "25"),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "key", value: YouTubeAPIConfig.apiKey)
        ]
        guard let url = components.url else { throw YouTubeServiceError.invalidResponse }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse else { throw YouTubeServiceError.invalidResponse }
        guard http.statusCode == 200 else {
            var apiMessage: String?
            if let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let apiError = root["error"] as? [String: Any] {
                apiMessage = apiError["message"] as? String
            }
            throw YouTubeServiceError.api(apiMessage ?? "Ошибка YouTube API (\(http.statusCode)). Проверь API-ключ и ограничения ключа.")
        }
        struct SearchResponse: Decodable { let items: [YouTubeVideo] }
        return try JSONDecoder().decode(SearchResponse.self, from: data).items
    }
    func rateVideo(_ videoID: String, rating: String = "like", accessToken: String) async throws {
        var components = URLComponents(string: "https://www.googleapis.com/youtube/v3/videos/rate")!
        components.queryItems = [
            URLQueryItem(name: "id", value: videoID),
            URLQueryItem(name: "rating", value: rating)
        ]
        guard let url = components.url else { throw YouTubeServiceError.invalidResponse }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        try validateAuthorizedResponse(response, data: data)
    }

    func postComment(videoID: String, text: String, accessToken: String) async throws {
        var components = URLComponents(string: "https://www.googleapis.com/youtube/v3/commentThreads")!
        components.queryItems = [URLQueryItem(name: "part", value: "snippet")]
        guard let url = components.url else { throw YouTubeServiceError.invalidResponse }

        let payload: [String: Any] = [
            "snippet": [
                "videoId": videoID,
                "topLevelComment": [
                    "snippet": ["textOriginal": text]
                ]
            ]
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let (data, response) = try await URLSession.shared.data(for: request)
        try validateAuthorizedResponse(response, data: data)
    }

    private func validateAuthorizedResponse(_ response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw YouTubeServiceError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            var message = "YouTube API error (\(http.statusCode))."
            if let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let apiError = root["error"] as? [String: Any] {
                let description = apiError["message"] as? String
                let reason = (apiError["errors"] as? [[String: Any]])?.first?["reason"] as? String
                if let reason {
                    message += " Причина: \(reason)."
                }
                if let description {
                    message += " \(description)"
                }
            }
            throw YouTubeServiceError.api(message)
        }
    }

}
