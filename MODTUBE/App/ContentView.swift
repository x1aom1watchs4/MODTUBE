import SwiftUI

private enum MODTheme {
    static let background = Color(red: 0.055, green: 0.063, blue: 0.085)
    static let surface = Color(red: 0.105, green: 0.12, blue: 0.15)
    static let accent = Color(red: 0.55, green: 0.88, blue: 0.78)
}

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem { Label("Главная", systemImage: "house.fill") }
                .tag(0)
            SearchView()
                .tabItem { Label("Поиск", systemImage: "magnifyingglass") }
                .tag(1)
            LibraryView()
                .tabItem { Label("Библиотека", systemImage: "books.vertical") }
                .tag(2)
            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .accentColor(MODTheme.accent)
    }
}

private struct HomeView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("MODTUBE").font(.caption.weight(.bold)).tracking(2).foregroundColor(MODTheme.accent)
                        Text("Для тебя").font(.largeTitle.bold())
                        Text("Твоя видеолента начинается здесь").foregroundColor(.secondary)
                    }
                    RoundedRectangle(cornerRadius: 26)
                        .fill(MODTheme.surface)
                        .frame(height: 190)
                        .overlay {
                            VStack(spacing: 12) {
                                Image(systemName: "play.rectangle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(MODTheme.accent)
                                Text("Видео появятся после подключения источника")
                                    .font(.subheadline)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            }
                        }
                    Text("Твои разделы").font(.title2.bold())
                    HStack(spacing: 12) {
                        quickTile("История", icon: "clock")
                        quickTile("Избранное", icon: "heart")
                    }
                }
                .padding()
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .navigationViewStyle(.stack)
    }

    private func quickTile(_ title: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundColor(MODTheme.accent)
            Text(title).font(.subheadline.weight(.semibold))
            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(MODTheme.surface)
        .cornerRadius(18)
    }
}

private struct SearchView: View {
    @State private var query = ""
    var body: some View {
        NavigationView {
            VStack {
                TextField("Поиск видео", text: $query)
                    .padding()
                    .background(MODTheme.surface)
                    .cornerRadius(16)
                    .padding()
                Spacer()
                Text("Подключение поиска будет добавлено следующим этапом.")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            }
            .background(MODTheme.background.ignoresSafeArea())
            .navigationTitle("Поиск")
        }
        .navigationViewStyle(.stack)
    }
}

private struct LibraryView: View {
    var body: some View {
        NavigationView {
            List {
                Label("История", systemImage: "clock")
                Label("Избранное", systemImage: "heart")
                Label("Сохранённое", systemImage: "bookmark")
            }
            .navigationTitle("Библиотека")
        }
        .navigationViewStyle(.stack)
    }
}

private struct SettingsView: View {
    var body: some View {
        NavigationView {
            List {
                Section("Воспроизведение") {
                    Label("Качество видео", systemImage: "4k.tv")
                    Label("Настройки плеера", systemImage: "play.rectangle")
                }
                Section("Оформление") {
                    Label("Тёмная тема", systemImage: "moon.fill")
                    Label("Цвет акцента", systemImage: "paintpalette")
                }
                Section("О приложении") {
                    HStack {
                        Text("MODTUBE")
                        Spacer()
                        Text("0.1.0").foregroundColor(.secondary)
                    }
                    Text("Ранний прототип интерфейса")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Настройки")
        }
        .navigationViewStyle(.stack)
    }
}
