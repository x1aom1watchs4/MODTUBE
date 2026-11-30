import SwiftUI
import WebKit

private enum MODTheme {
    static let background = Color(red: 0.055, green: 0.055, blue: 0.055)
    static let surface = Color(red: 0.13, green: 0.13, blue: 0.13)
    static let accent = Color(red: 0.96, green: 0.12, blue: 0.12)
    static let secondaryText = Color(red: 0.68, green: 0.68, blue: 0.68)
}

struct ContentView: View {
    @State private var selectedTab = 0
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView { selectedTab = 1 }
                .tabItem { Label("Главная", systemImage: "house.fill") }.tag(0)
            SearchView()
                .tabItem { Label("Поиск", systemImage: "magnifyingglass") }.tag(1)
            ShortsView()
                .tabItem { Label("Shorts", systemImage: "play.rectangle.on.rectangle") }.tag(2)
            LibraryView()
                .tabItem { Label("Библиотека", systemImage: "books.vertical") }.tag(3)
            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }.tag(4)
        }
        .accentColor(MODTheme.accent)
        .preferredColorScheme(.dark)
    }
}

private struct HomeView: View {
    let openSearch: () -> Void
    @State private var selectedCategory = "Все"
    private let categories = ["Все", "Музыка", "Игры", "Новости", "Технологии", "Обучение"]

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 7).fill(MODTheme.accent).frame(width: 31, height: 22)
                            Image(systemName: "play.fill").font(.system(size: 11, weight: .black)).foregroundColor(.white)
                        }
                        Text("MOD").font(.system(size: 21, weight: .black, design: .rounded))
                        Text("TUBE").font(.system(size: 21, weight: .regular, design: .rounded))
                        Spacer()
                        Button(action: openSearch) {
                            Image(systemName: "magnifyingglass").font(.system(size: 20))
                                .foregroundColor(.white).frame(width: 42, height: 42)
                        }
                    }.padding(.horizontal, 16).padding(.top, 8)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { category in
                                Button { selectedCategory = category } label: {
                                    Text(category).font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14).padding(.vertical, 9)
                                        .background(selectedCategory == category ? Color.white : MODTheme.surface)
                                        .foregroundColor(selectedCategory == category ? .black : .white)
                                        .cornerRadius(9)
                                }.buttonStyle(.plain)
                            }
                        }.padding(.horizontal, 16)
                    }

                    Button(action: openSearch) {
                        VStack(alignment: .leading, spacing: 0) {
                            ZStack {
                                Rectangle().fill(Color(red: 0.16, green: 0.16, blue: 0.16)).aspectRatio(16/9, contentMode: .fit)
                                Image(systemName: "play.rectangle.fill").font(.system(size: 48)).foregroundColor(MODTheme.accent)
                            }
                            HStack(alignment: .top, spacing: 12) {
                                Circle().fill(MODTheme.accent).frame(width: 38, height: 38)
                                    .overlay(Image(systemName: "play.fill").font(.system(size: 13)).foregroundColor(.white))
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Найди видео на YouTube").font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                                    Text("Выполни поиск и смотри ролики в MODTUBE").font(.caption).foregroundColor(MODTheme.secondaryText)
                                }
                                Spacer()
                                Image(systemName: "ellipsis").foregroundColor(.white)
                            }.padding(12)
                        }
                    }.buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Что посмотреть?").font(.title3.bold()).padding(.horizontal, 16)
                        Button(action: openSearch) {
                            HStack(spacing: 12) {
                                Image(systemName: "magnifyingglass").font(.title3).foregroundColor(.white)
                                Text("Поиск видео, каналов и тем").foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundColor(MODTheme.secondaryText)
                            }.padding(15).background(MODTheme.surface).cornerRadius(12).padding(.horizontal, 16)
                        }.buttonStyle(.plain)
                    }
                }.padding(.bottom, 24)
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
    @State private var isSending = false
    @EnvironmentObject private var googleAuth: GoogleAuthManager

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
                        Button { postComment() } label: {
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
                }.padding()
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationTitle("Просмотр").navigationBarTitleDisplayMode(.inline)
        }.navigationViewStyle(.stack)
    }

    private func rateVideo() {
        guard !isSending else { return }
        isSending = true
        status = nil
        Task {
            do {
                let token = try await googleAuth.accessToken()
                try await YouTubeService.shared.rateVideo(video.id, accessToken: token)
                await MainActor.run {
                    status = "Лайк отправлен."
                    isSending = false
                }
            } catch {
                await MainActor.run {
                    status = error.localizedDescription
                    isSending = false
                }
            }
        }
    }

    private func postComment() {
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        isSending = true
        status = nil
        Task {
            do {
                let token = try await googleAuth.accessToken()
                try await YouTubeService.shared.postComment(videoID: video.id, text: text, accessToken: token)
                await MainActor.run {
                    comment = ""
                    status = "Комментарий опубликован."
                    isSending = false
                }
            } catch {
                await MainActor.run {
                    status = error.localizedDescription
                    isSending = false
                }
            }
        }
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
        // Load the YouTube player as the top-level document. Embedding it inside
        // loadHTMLString can leave WKWebView without a usable HTTP Referer,
        // which causes YouTube player error 153 on some iOS versions.
        guard let bundleID = Bundle.main.bundleIdentifier?.lowercased(),
              let referrerURL = URL(string: "https://\(bundleID)"),
              let url = URL(string:
                "https://www.youtube.com/embed/\(videoID)?playsinline=1&controls=1&rel=0"
              ) else { return }

        if webView.url != url {
            var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
            // YouTube requires an HTTP Referer (or equivalent app identity)
            // for embedded players. iOS WKWebView does not reliably supply one.
            request.setValue(referrerURL.absoluteString, forHTTPHeaderField: "Referer")
            webView.load(request)
        }
    }
}


private struct ShortsView: View {
    @State private var videos: [YouTubeVideo] = []
    @State private var isLoading = false
    @State private var error: String?
    @State private var selectedVideo: YouTubeVideo?

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.rectangle.fill").foregroundColor(MODTheme.accent)
                        Text("Shorts").font(.title2.bold())
                        Spacer()
                        Button(action: loadShorts) {
                            Image(systemName: "arrow.clockwise").foregroundColor(.white)
                        }
                    }.padding(.horizontal, 16).padding(.top, 12)

                    Text("Короткие видео, найденные через YouTube").font(.caption).foregroundColor(MODTheme.secondaryText).padding(.horizontal, 16)

                    if isLoading {
                        ProgressView("Загружаем видео…").frame(maxWidth: .infinity).padding(30)
                    } else if let error {
                        Text(error).font(.footnote).foregroundColor(.orange).padding()
                    } else if videos.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "play.rectangle").font(.system(size: 42)).foregroundColor(MODTheme.accent)
                            Text("Лента Shorts пока пустая").font(.headline)
                            Button("Загрузить Shorts", action: loadShorts).foregroundColor(MODTheme.accent)
                        }.frame(maxWidth: .infinity).padding(40)
                    } else {
                        LazyVStack(spacing: 18) {
                            ForEach(videos) { video in
                                Button { selectedVideo = video } label: {
                                    VStack(alignment: .leading, spacing: 9) {
                                        ZStack(alignment: .bottomTrailing) {
                                            AsyncImage(url: video.thumbnailURL) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Rectangle().fill(MODTheme.surface)
                                                    .overlay(Image(systemName: "play.fill").font(.largeTitle).foregroundColor(MODTheme.accent))
                                            }
                                            .frame(maxWidth: .infinity).aspectRatio(9/16, contentMode: .fit)
                                            .clipped().cornerRadius(12)
                                            Image(systemName: "play.fill").font(.title2).foregroundColor(.white)
                                                .padding(14).shadow(radius: 5)
                                        }
                                        Text(video.title).font(.subheadline.weight(.semibold)).foregroundColor(.white).lineLimit(2)
                                        Text(video.channelTitle).font(.caption).foregroundColor(MODTheme.secondaryText)
                                    }
                                    .padding(.horizontal, 16)
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }.padding(.bottom, 24)
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .onAppear { if videos.isEmpty { loadShorts() } }
            .sheet(item: $selectedVideo) { video in VideoDetailView(video: video) }
        }.navigationViewStyle(.stack)
    }

    private func loadShorts() {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        Task {
            do {
                let found = try await YouTubeService.shared.search("shorts")
                await MainActor.run {
                    videos = found
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    isLoading = false
                }
            }
        }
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
    @EnvironmentObject private var googleAuth: GoogleAuthManager

    var body: some View {
        NavigationView {
            List {
                Section("Поиск и просмотр") {
                    Label("YouTube Data API v3", systemImage: "key")
                    Text(YouTubeAPIConfig.isConfigured ? "API-ключ подключён" : "API-ключ не настроен. Добавь YOUTUBE_API_KEY в GitHub Secrets и пересобери приложение.")
                        .font(.footnote).foregroundColor(.secondary)
                }
                Section("Аккаунт YouTube") {
                    if let email = googleAuth.email {
                        Label(googleAuth.displayName ?? "Google аккаунт", systemImage: "person.crop.circle.fill")
                        Text(email).font(.footnote).foregroundColor(.secondary)
                        Button("Выйти из Google", role: .destructive) {
                            googleAuth.signOut()
                        }
                    } else {
                        Button {
                            googleAuth.signIn()
                        } label: {
                            Label(googleAuth.isBusy ? "Подключение…" : "Войти через Google", systemImage: "person.crop.circle")
                        }
                        .disabled(googleAuth.isBusy)
                    }
                    if let message = googleAuth.errorMessage {
                        Text(message).font(.footnote).foregroundColor(.orange)
                    }
                    Text("Google запросит разрешение на действия с YouTube. Лайки и комментарии отправляются только после твоего подтверждения.")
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
