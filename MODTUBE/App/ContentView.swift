import SwiftUI
import WebKit

private enum MODTheme {
    static let background = Color(red: 0.055, green: 0.063, blue: 0.085)
    static let surface = Color(red: 0.105, green: 0.12, blue: 0.15)
    static let accent = Color(red: 0.55, green: 0.88, blue: 0.78)
}

struct ContentView: View {
    @State private var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView { selectedTab = 1 }
                .tabItem { Label("Главная", systemImage: "house.fill") }.tag(0)
            SearchView()
                .tabItem { Label("Поиск", systemImage: "magnifyingglass") }.tag(1)
            LibraryView()
                .tabItem { Label("Библиотека", systemImage: "books.vertical") }.tag(2)
            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }.tag(3)
        }
        .accentColor(MODTheme.accent)
        .preferredColorScheme(.dark)
    }
}

private struct HomeView: View {
    let openSearch: () -> Void
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("MODTUBE").font(.caption.weight(.bold)).tracking(2).foregroundColor(MODTheme.accent)
                        Text("Смотри интересное").font(.largeTitle.bold())
                        Text("Ищи ролики и открывай их прямо в приложении").foregroundColor(.secondary)
                    }
                    Button(action: openSearch) {
                        Label("Найти видео", systemImage: "magnifyingglass")
                            .font(.headline).frame(maxWidth: .infinity).padding()
                            .background(MODTheme.accent).foregroundColor(.black).cornerRadius(16)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Поиск по YouTube", systemImage: "play.rectangle.fill")
                            .font(.title3.bold()).foregroundColor(MODTheme.accent)
                        Text("Результаты поиска открываются во встроенном YouTube-плеере. Для поиска нужен API-ключ YouTube Data API v3.")
                            .foregroundColor(.secondary)
                    }
                    .padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(MODTheme.surface).cornerRadius(20)
                }.padding()
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }.navigationViewStyle(.stack)
    }
}

private struct SearchView: View {
    @State private var query = ""
    @State private var videos: [YouTubeVideo] = []
    @State private var isLoading = false
    @State private var error: String?
    @State private var selectedVideo: YouTubeVideo?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Название видео или канала", text: $query)
                        .submitLabel(.search)
                        .onSubmit { search() }
                    Button(action: search) {
                        Image(systemName: "arrow.right.circle.fill").font(.title2).foregroundColor(MODTheme.accent)
                    }.disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
                .padding(13).background(MODTheme.surface).cornerRadius(16).padding()
                if isLoading { ProgressView("Ищем видео…").padding() }
                if let error = error {
                    Text(error).font(.footnote).foregroundColor(.orange).padding(.horizontal)
                }
                if videos.isEmpty && !isLoading {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "play.rectangle").font(.system(size: 38)).foregroundColor(MODTheme.accent)
                        Text("Найди видео").font(.headline)
                        Text("Введи запрос и нажми Enter или стрелку.").font(.subheadline).foregroundColor(.secondary)
                    }.multilineTextAlignment(.center).padding()
                    Spacer()
                } else {
                    List(videos) { video in
                        Button { selectedVideo = video } label: {
                            HStack(spacing: 12) {
                                AsyncImage(url: video.thumbnailURL) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Rectangle().fill(MODTheme.surface).overlay(Image(systemName: "play.fill"))
                                }
                                .frame(width: 132, height: 76).clipped().cornerRadius(10)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(video.title).font(.subheadline.weight(.semibold)).lineLimit(2).foregroundColor(.primary)
                                    Text(video.channelTitle).font(.caption).foregroundColor(.secondary).lineLimit(1)
                                }
                            }.padding(.vertical, 4)
                        }.listRowBackground(MODTheme.background)
                    }.listStyle(.plain)
                }
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationTitle("Поиск")
            .sheet(item: $selectedVideo) { video in VideoDetailView(video: video) }
        }.navigationViewStyle(.stack)
    }

    private func search() {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return }
        isLoading = true; error = nil
        Task {
            do {
                let found = try await YouTubeService.shared.search(term)
                await MainActor.run { videos = found; isLoading = false }
            } catch {
                await MainActor.run { self.error = error.localizedDescription; isLoading = false }
            }
        }
    }
}

private struct VideoDetailView: View {
    let video: YouTubeVideo
    @Environment(\.openURL) private var openURL
    @State private var comment = ""
    @State private var status: String?
    @State private var comments: [YouTubeComment] = []
    @State private var isLoadingComments = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    YouTubePlayer(videoID: video.id)
                        .frame(height: 220).background(.black).cornerRadius(14)
                    Button {
                        if let url = URL(string: "https://www.youtube.com/watch?v=\(video.id)") {
                            openURL(url)
                        }
                    } label: {
                        Label("Открыть видео на YouTube", systemImage: "safari")
                            .frame(maxWidth: .infinity).padding(12)
                            .background(MODTheme.surface).cornerRadius(14)
                    }
                    .buttonStyle(.plain)
                    Text(video.title).font(.title3.bold())
                    Text(video.channelTitle).font(.subheadline).foregroundColor(.secondary)
                    HStack(spacing: 12) {
                        Button { rateVideo() } label: {
                            Label("Нравится", systemImage: "hand.thumbsup")
                                .frame(maxWidth: .infinity).padding(12)
                                .background(MODTheme.surface).cornerRadius(14)
                        }
                        Button { status = "Для лайков и комментариев нужно подключить OAuth-клиент Google в настройках сборки." } label: {
                            Label("Комментировать", systemImage: "bubble.right")
                                .frame(maxWidth: .infinity).padding(12)
                                .background(MODTheme.surface).cornerRadius(14)
                        }
                    }.buttonStyle(.plain)
                    if let status = status {
                        Text(status).font(.footnote).foregroundColor(.orange)
                    }
                    Divider()
                    Text("Комментарии").font(.title3.bold())
                    HStack {
                        TextField("Написать комментарий…", text: $comment)
                            .textFieldStyle(.roundedBorder)
                        Button(action: postComment) {
                            Image(systemName: "paperplane.fill").foregroundColor(MODTheme.accent)
                        }.disabled(comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    if isLoadingComments { ProgressView() }
                    ForEach(comments) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.author).font(.caption.bold()).foregroundColor(MODTheme.accent)
                            Text(item.text).font(.subheadline)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 6)
                    }
                    Text("Комментарии и публикация станут доступны после настройки OAuth-доступа Google.")
                        .font(.caption).foregroundColor(.secondary)
                }.padding()
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationTitle("Просмотр").navigationBarTitleDisplayMode(.inline)
        }.navigationViewStyle(.stack)
    }

    private func rateVideo() {
        status = "Для отправки лайка требуется OAuth-авторизация Google. API-ключа недостаточно."
    }
    private func postComment() {
        status = "Для публикации комментария требуется OAuth-авторизация Google. Текст пока не отправлен."
    }
}

private struct YouTubePlayer: UIViewRepresentable {
    let videoID: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .all
        let view = WKWebView(frame: .zero, configuration: config)
        view.scrollView.isScrollEnabled = false
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.backgroundColor = .black
        return view
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        let html = """
        <!doctype html>
        <html>
        <head>
          <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
          <style>
            html, body { margin: 0; padding: 0; width: 100%; height: 100%; background: #000; overflow: hidden; }
            iframe { position: absolute; inset: 0; width: 100%; height: 100%; border: 0; }
          </style>
        </head>
        <body>
          <iframe
            src="https://www.youtube.com/embed/\(videoID)?playsinline=1&rel=0"
            title="YouTube video player"
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
            allowfullscreen>
          </iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube.com"))
    }
}

private struct LibraryView: View {
    var body: some View {
        NavigationView {
            List {
                Label("История просмотров YouTube", systemImage: "clock")
                Label("Избранное", systemImage: "heart")
            }.navigationTitle("Библиотека")
        }.navigationViewStyle(.stack)
    }
}

private struct SettingsView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Поиск и просмотр") {
                    Label("YouTube Data API v3", systemImage: "key")
                    Text(YouTubeAPIConfig.isConfigured ? "API-ключ подключён" : "API-ключ не настроен. Добавь YOUTUBE_API_KEY в GitHub Secrets и пересобери приложение.")
                        .font(.footnote).foregroundColor(.secondary)
                }
                Section("Аккаунт") {
                    Text("Лайки и публикация комментариев требуют отдельной настройки OAuth Google.")
                        .font(.footnote).foregroundColor(.secondary)
                }
                Section("О приложении") {
                    HStack { Text("MODTUBE"); Spacer(); Text("0.2.0").foregroundColor(.secondary) }
                    Text("Неофициальный клиент. Воспроизведение использует встроенный YouTube-плеер.")
                        .font(.footnote).foregroundColor(.secondary)
                }
            }.navigationTitle("Настройки")
        }.navigationViewStyle(.stack)
    }
}
