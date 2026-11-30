import SwiftUI
import WebKit
import UIKit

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
    @State private var videos: [YouTubeVideo] = []
    @State private var selectedVideo: YouTubeVideo?
    @State private var isLoading = false
    @State private var error: String?
    @AppStorage("mod_compact_feed") private var compactFeed = false
    private let categories = ["Все", "Музыка", "Игры", "Новости", "Технологии", "Обучение", "Спорт"]

    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: compactFeed ? 11 : 18) {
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
                        Button { loadFeed() } label: {
                            Image(systemName: "arrow.clockwise").foregroundColor(.white).frame(width: 34, height: 42)
                        }
                    }.padding(.horizontal, 16).padding(.top, 8)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(categories, id: \.self) { category in
                                Button {
                                    selectedCategory = category
                                    loadFeed()
                                } label: {
                                    Text(category).font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14).padding(.vertical, 9)
                                        .background(selectedCategory == category ? Color.white : MODTheme.surface)
                                        .foregroundColor(selectedCategory == category ? .black : .white)
                                        .cornerRadius(9)
                                }.buttonStyle(.plain)
                            }
                        }.padding(.horizontal, 16)
                    }

                    if isLoading && videos.isEmpty {
                        ProgressView("Загружаем рекомендации…").frame(maxWidth: .infinity).padding(30)
                    } else if let error, videos.isEmpty {
                        VStack(spacing: 10) {
                            Text(error).font(.footnote).foregroundColor(.orange).multilineTextAlignment(.center)
                            Button("Повторить", action: loadFeed).foregroundColor(MODTheme.accent)
                        }.frame(maxWidth: .infinity).padding(25)
                    } else if videos.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "play.rectangle.fill").font(.system(size: 42)).foregroundColor(MODTheme.accent)
                            Text("Подбираем видео").font(.headline)
                        }.frame(maxWidth: .infinity).padding(30)
                    } else {
                        LazyVStack(spacing: compactFeed ? 12 : 20) {
                            ForEach(videos) { video in
                                Button { selectedVideo = video } label: {
                                    VStack(alignment: .leading, spacing: 10) {
                                        ZStack(alignment: .bottomTrailing) {
                                            AsyncImage(url: video.thumbnailURL) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Rectangle().fill(MODTheme.surface)
                                                    .overlay(Image(systemName: "play.fill").font(.largeTitle).foregroundColor(MODTheme.accent))
                                            }
                                            .frame(maxWidth: .infinity).aspectRatio(16/9, contentMode: .fit)
                                            .clipped()
                                            Text("▶").font(.caption2.bold()).padding(.horizontal, 6).padding(.vertical, 4)
                                                .background(.black.opacity(0.8)).cornerRadius(4).padding(8)
                                        }
                                        HStack(alignment: .top, spacing: 11) {
                                            Circle().fill(MODTheme.surface).frame(width: 38, height: 38)
                                                .overlay(Image(systemName: "play.fill").font(.caption).foregroundColor(MODTheme.accent))
                                            VStack(alignment: .leading, spacing: 5) {
                                                Text(video.title).font(.subheadline.weight(.semibold))
                                                    .foregroundColor(.white).multilineTextAlignment(.leading).lineLimit(2)
                                                Text(video.channelTitle).font(.caption).foregroundColor(MODTheme.secondaryText)
                                            }
                                            Spacer(minLength: 0)
                                            Image(systemName: "ellipsis").foregroundColor(.white)
                                        }
                                    }.padding(.horizontal, 0)
                                }.buttonStyle(.plain)
                            }
                        }.padding(.horizontal, 12)
                    }
                }.padding(.bottom, 24)
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .onAppear { if videos.isEmpty { loadFeed() } }
            .sheet(item: $selectedVideo) { video in VideoDetailView(video: video) }
        }.navigationViewStyle(.stack)
    }

    private func loadFeed() {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        let query = selectedCategory == "Все" ? "popular videos" : selectedCategory
        Task {
            do {
                let found = try await YouTubeService.shared.search(query)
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
    @State private var currentIndex = 0
    @State private var isLoading = false
    @State private var error: String?
    @State private var showingComments = false
    @State private var status: String?
    @AppStorage("mod_auto_load_shorts") private var autoLoadShorts = true
    @EnvironmentObject private var googleAuth: GoogleAuthManager

    private var currentVideo: YouTubeVideo? {
        guard videos.indices.contains(currentIndex) else { return nil }
        return videos[currentIndex]
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                MODTheme.background.ignoresSafeArea()
                if let video = currentVideo {
                    ZStack(alignment: .bottom) {
                        YouTubePlayer(videoID: video.id)
                            .frame(width: proxy.size.width, height: proxy.size.height)
                            .background(.black)
                        LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .center, endPoint: .bottom)
                            .allowsHitTesting(false)
                        VStack {
                            HStack {
                                Text("Shorts").font(.title2.bold())
                                Spacer()
                                Button(action: loadShorts) {
                                    Image(systemName: "arrow.clockwise").font(.title3).padding(10)
                                }
                            }.padding(.horizontal, 16).padding(.top, 8)
                            Spacer()
                            HStack(alignment: .bottom, spacing: 12) {
                                VStack(alignment: .leading, spacing: 9) {
                                    Text(video.channelTitle).font(.subheadline.bold())
                                    Text(video.title).font(.subheadline).lineLimit(3)
                                    if let status {
                                        Text(status).font(.caption).foregroundColor(.orange)
                                    }
                                }
                                Spacer(minLength: 0)
                                VStack(spacing: 24) {
                                    Button(action: likeCurrentVideo) {
                                        Image(systemName: "hand.thumbsup.fill").font(.system(size: 25))
                                            .foregroundColor(.white).frame(width: 48, height: 48)
                                    }
                                    Button { showingComments = true } label: {
                                        Image(systemName: "bubble.right.fill").font(.system(size: 25))
                                            .foregroundColor(.white).frame(width: 48, height: 48)
                                    }
                                    Button(action: shareCurrentVideo) {
                                        Image(systemName: "arrowshape.turn.up.right.fill").font(.system(size: 24))
                                            .foregroundColor(.white).frame(width: 48, height: 48)
                                    }
                                    Button(action: nextVideo) {
                                        Image(systemName: "chevron.down.circle.fill").font(.system(size: 28))
                                            .foregroundColor(.white).frame(width: 48, height: 48)
                                    }
                                }
                            }.padding(.horizontal, 14).padding(.bottom, 22)
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(DragGesture(minimumDistance: 35).onEnded { value in
                        if value.translation.height < -35 { nextVideo() }
                        else if value.translation.height > 35 { previousVideo() }
                    })
                } else if isLoading {
                    ProgressView("Загружаем Shorts…").tint(.white)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "play.rectangle.fill").font(.system(size: 48)).foregroundColor(MODTheme.accent)
                        Text(error ?? "Лента Shorts пока пуста").font(.headline)
                        Button("Повторить", action: loadShorts).foregroundColor(MODTheme.accent)
                    }.padding()
                }
            }
            .sheet(isPresented: $showingComments) {
                if let video = currentVideo {
                    ShortsCommentsSheet(video: video)
                        .environmentObject(googleAuth)
                }
            }
            .onAppear {
                if videos.isEmpty && autoLoadShorts { loadShorts() }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func loadShorts() {
        guard !isLoading else { return }
        isLoading = true
        error = nil
        Task {
            do {
                // Search results are candidates, not a guaranteed official Shorts feed.
                let found = try await YouTubeService.shared.search("shorts")
                await MainActor.run {
                    videos = found
                    currentIndex = 0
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

    private func nextVideo() {
        guard !videos.isEmpty else { return }
        currentIndex = (currentIndex + 1) % videos.count
        status = nil
    }

    private func previousVideo() {
        guard !videos.isEmpty else { return }
        currentIndex = (currentIndex - 1 + videos.count) % videos.count
        status = nil
    }

    private func likeCurrentVideo() {
        guard let video = currentVideo else { return }
        Task {
            do {
                let token = try await googleAuth.accessToken()
                try await YouTubeService.shared.rateVideo(video.id, accessToken: token)
                await MainActor.run { status = "Лайк отправлен" }
            } catch {
                await MainActor.run { status = error.localizedDescription }
            }
        }
    }

    private func shareCurrentVideo() {
        guard let video = currentVideo,
              let url = URL(string: "https://www.youtube.com/shorts/\(video.id)") else { return }
        UIApplication.shared.open(url)
    }
}

private struct ShortsCommentsSheet: View {
    let video: YouTubeVideo
    @EnvironmentObject private var googleAuth: GoogleAuthManager
    @Environment(\.dismiss) private var dismiss
    @AppStorage("mod_confirm_comment") private var confirmComment = true
    @State private var comment = ""
    @State private var status: String?
    @State private var isSending = false
    @State private var showConfirmation = false

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Capsule().fill(Color.secondary.opacity(0.5)).frame(width: 38, height: 5).frame(maxWidth: .infinity).padding(.top, 8)
                Text("Комментарии").font(.title2.bold())
                Text(video.title).font(.caption).foregroundColor(.secondary).lineLimit(2)
                Divider()
                Text("Напиши комментарий к этому видео").font(.subheadline)
                Spacer()
                VStack(spacing: 10) {
                    TextField("Добавить комментарий…", text: $comment)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        if confirmComment { showConfirmation = true } else { sendComment() }
                    } label: {
                        HStack {
                            Spacer()
                            if isSending { ProgressView().tint(.white) }
                            Text("Отправить").fontWeight(.semibold)
                            Spacer()
                        }.padding(13).background(MODTheme.accent).foregroundColor(.white).cornerRadius(12)
                    }.disabled(comment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                    if let status {
                        Text(status).font(.footnote).foregroundColor(.secondary)
                    }
                }
            }.padding(.horizontal, 18).background(MODTheme.background.ignoresSafeArea())
                .navigationBarHidden(true)
                .confirmationDialog("Опубликовать комментарий?", isPresented: $showConfirmation, titleVisibility: .visible) {
                    Button("Опубликовать") { sendComment() }
                    Button("Отмена", role: .cancel) {}
                }
        }.navigationViewStyle(.stack)
    }

    private func sendComment() {
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        isSending = true
        Task {
            do {
                let token = try await googleAuth.accessToken()
                try await YouTubeService.shared.postComment(videoID: video.id, text: text, accessToken: token)
                await MainActor.run {
                    status = "Комментарий опубликован"
                    comment = ""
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
    @AppStorage("mod_auto_load_shorts") private var autoLoadShorts = true
    @AppStorage("mod_confirm_comment") private var confirmComment = true
    @AppStorage("mod_compact_feed") private var compactFeed = false

    var body: some View {
        NavigationView {
            List {
                Section("Аккаунт YouTube") {
                    if let email = googleAuth.email {
                        Label(googleAuth.displayName ?? "Google аккаунт", systemImage: "person.crop.circle.fill")
                        Text(email).font(.footnote).foregroundColor(.secondary)
                        Button("Выйти из Google", role: .destructive) { googleAuth.signOut() }
                    } else {
                        Button { googleAuth.signIn() } label: {
                            Label(googleAuth.isBusy ? "Подключение…" : "Войти через Google", systemImage: "person.crop.circle")
                        }.disabled(googleAuth.isBusy)
                    }
                    if let message = googleAuth.errorMessage {
                        Text(message).font(.footnote).foregroundColor(.orange)
                    }
                }

                Section {
                    Toggle(isOn: $autoLoadShorts) {
                        Label("Автозагрузка Shorts", systemImage: "play.rectangle")
                    }
                    Toggle(isOn: $confirmComment) {
                        Label("Подтверждать комментарии", systemImage: "checkmark.bubble")
                    }
                    Toggle(isOn: $compactFeed) {
                        Label("Компактная лента", systemImage: "rectangle.compress.vertical")
                    }
                } header: {
                    Text("Настройки модов")
                } footer: {
                    Text("Настройки сохраняются на устройстве и сразу влияют на поведение MODTUBE.")
                }

                Section("Поиск и просмотр") {
                    Label("YouTube Data API v3", systemImage: "key")
                    Text(YouTubeAPIConfig.isConfigured ? "API-ключ подключён" : "API-ключ не настроен. Добавь YOUTUBE_API_KEY в GitHub Secrets и пересобери приложение.")
                        .font(.footnote).foregroundColor(.secondary)
                    Text("Воспроизведение использует встроенный YouTube-плеер.")
                        .font(.footnote).foregroundColor(.secondary)
                }

                Section("О приложении") {
                    HStack { Text("MODTUBE"); Spacer(); Text("0.3.0").foregroundColor(.secondary) }
                    Text("Неофициальный клиент YouTube.")
                        .font(.footnote).foregroundColor(.secondary)
                }
            }
            .navigationTitle("Настройки")
        }.navigationViewStyle(.stack)
    }
}
