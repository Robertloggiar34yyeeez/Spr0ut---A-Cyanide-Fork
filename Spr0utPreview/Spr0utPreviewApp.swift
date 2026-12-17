import SwiftUI
import WebKit

private struct Tweak: Identifiable, Hashable {
    let id: String
    let name: String
    let summary: String
    let category: String
    let icon: String
    static let all: [Tweak] = [
        .init(id: "miibounce", name: "MiiBounce", summary: "Make notification icons bounce.", category: "Home Screen", icon: "app.badge"),
        .init(id: "homeslots", name: "HomeSlots", summary: "Switch between saved layouts.", category: "Home Screen", icon: "square.grid.2x2"),
        .init(id: "gameon", name: "GameOn", summary: "A controller-friendly gaming hub.", category: "Gaming", icon: "gamecontroller"),
        .init(id: "prysm27", name: "Prysm 27", summary: "A new Control Center layout.", category: "Control Center", icon: "slider.horizontal.3"),
        .init(id: "legacy-wifi", name: "Legacy Wi-Fi", summary: "A classic connectivity panel.", category: "Control Center", icon: "wifi"),
        .init(id: "plampycc", name: "PlampyCC", summary: "Personalize control symbols.", category: "Control Center", icon: "paintbrush"),
        .init(id: "musicimport", name: "MusicImport", summary: "Preview audio library imports.", category: "Music", icon: "music.note")
    ]
}

@main
struct Spr0utPreviewApp: App {
    var body: some Scene {
        WindowGroup { SproutRoot() }
    }
}

private enum SproutTab: Hashable { case home, tweaks, library, settings }

private struct SproutRoot: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("sprout.saved") private var savedIDs = ""
    @AppStorage("sprout.motion") private var motion = true
    @State private var tab: SproutTab = .home
    @State private var query = ""

    private var tint: Color {
        colorScheme == .dark ? Color(red: 0.42, green: 0.87, blue: 0.62) : Color(red: 0.075, green: 0.451, blue: 0.275)
    }
    private var saved: Set<String> { Set(savedIDs.split(separator: ",").map(String.init)) }
    private func toggleSaved(_ tweak: Tweak) {
        var next = saved
        if next.contains(tweak.id) { next.remove(tweak.id) } else { next.insert(tweak.id) }
        savedIDs = next.sorted().joined(separator: ",")
    }
    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                home
                    .navigationTitle("Spr0ut")
                    .navigationDestination(for: Tweak.self) { detail($0) }
            }
            .tabItem { Label("Home", systemImage: "house") }.tag(SproutTab.home)
            NavigationStack {
                List {
                    ForEach(Tweak.all.filter { query.isEmpty || ("\($0.name) \($0.category) \($0.summary)").localizedCaseInsensitiveContains(query) }) { tweak in
                        NavigationLink(value: tweak) { tweakRow(tweak) }
                    }
                }
                .navigationTitle("Tweaks")
                .searchable(text: $query, prompt: "Search tweaks")
                .navigationDestination(for: Tweak.self) { detail($0) }
            }
            .tabItem { Label("Tweaks", systemImage: "square.grid.2x2") }.tag(SproutTab.tweaks)
            NavigationStack {
                List {
                    if saved.isEmpty {
                        ContentUnavailableView("No saved tweaks", systemImage: "bookmark", description: Text("Save a concept to revisit it here."))
                    } else {
                        ForEach(Tweak.all.filter { saved.contains($0.id) }) { tweak in
                            NavigationLink(value: tweak) { tweakRow(tweak) }
                        }
                    }
                }
                .navigationTitle("Library")
                .navigationDestination(for: Tweak.self) { detail($0) }
            }
            .tabItem { Label("Library", systemImage: "bookmark") }.tag(SproutTab.library)
            NavigationStack {
                Form {
                    Section("Appearance") {
                        Toggle("Animated previews", isOn: $motion)
                        Text("Animations also respect the system Reduce Motion setting.").font(.footnote).foregroundStyle(.secondary)
                    }
                    Section("About") {
                        LabeledContent("Build", value: "UI Preview 0.2")
                        LabeledContent("Target", value: "iOS 27.0.1")
                        Label("Concepts only. No system changes.", systemImage: "info.circle")
                    }
                }.navigationTitle("Settings")
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }.tag(SproutTab.settings)
        }
        .tint(tint)
    }

    private var home: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "leaf.fill")
                        .font(.largeTitle).foregroundStyle(tint)
                        .accessibilityHidden(true)
                    Text("Make it yours.").font(.title2.bold())
                    Text("Discover a more personal iPhone. Explore each tweak before deciding what you like.")
                        .font(.body).foregroundStyle(.secondary)
                    Label("Design preview · No device changes", systemImage: "info.circle")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button { tab = .tweaks } label: {
                        Text("Explore tweaks").font(.headline).frame(maxWidth: .infinity, minHeight: 44)
                    }.buttonStyle(.borderedProminent)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Featured").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button("See all") { tab = .tweaks }.frame(minHeight: 44)
                    }
                    ForEach(Array(Tweak.all.prefix(3))) { tweak in
                        NavigationLink(value: tweak) {
                            VStack(alignment: .leading, spacing: 12) {
                                VectorPreview(id: tweak.id, motion: motion)
                                HStack(alignment: .firstTextBaseline) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(tweak.name).font(.headline).foregroundStyle(.primary)
                                        Text(tweak.summary).font(.subheadline).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
                                }
                            }.padding(14)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }.buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityHint("Opens concept details")
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Browse by category").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    ForEach(["Home Screen", "Control Center", "Gaming", "Music"], id: \.self) { category in
                        Button {
                            query = category
                            tab = .tweaks
                        } label: {
                            HStack {
                                Text(category).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }.frame(minHeight: 44).padding(.horizontal, 12)
                        }.buttonStyle(.plain)
                    }
                }
            }.padding(.horizontal, 20).padding(.vertical, 16)
        }.background(Color(uiColor: .systemGroupedBackground))
    }

    private func tweakRow(_ tweak: Tweak) -> some View {
        HStack(spacing: 12) {
            Image(systemName: tweak.icon).font(.title3).foregroundStyle(tint).frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(tweak.name).font(.headline)
                Text(tweak.summary).font(.subheadline).foregroundStyle(.secondary)
            }
        }.frame(minHeight: 44)
    }

    private func detail(_ tweak: Tweak) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VectorPreview(id: tweak.id, motion: motion)
                Text(tweak.summary).font(.title3)
                Text("This is an illustrative preview, not an installed tweak. Runtime support is not verified.")
                    .foregroundStyle(.secondary)
                Button {
                    toggleSaved(tweak)
                } label: {
                    Label(saved.contains(tweak.id) ? "Remove from Library" : "Save to Library",
                          systemImage: saved.contains(tweak.id) ? "bookmark.slash" : "bookmark")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.borderedProminent)
            }.padding(20)
        }.navigationTitle(tweak.name).navigationBarTitleDisplayMode(.inline)
    }
}

private struct VectorPreview: View {
    let id: String
    let motion: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        LocalSVG(id: id, animate: motion && !reduceMotion)
            .aspectRatio(2, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

private struct LocalSVG: UIViewRepresentable {
    let id: String
    let animate: Bool

    final class Coordinator {
        var key = ""
    }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences.allowsContentJavaScript = false
        let view = WKWebView(frame: .zero, configuration: config)
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        return view
    }
    func updateUIView(_ view: WKWebView, context: Context) {
        let key = "\(id)-\(animate)"
        guard context.coordinator.key != key else { return }
        context.coordinator.key = key
        guard let url = Bundle.main.url(forResource: id, withExtension: "svg", subdirectory: "Previews"),
              let svg = try? String(contentsOf: url, encoding: .utf8) else { return }
        let motionCSS = animate ? "" : "*{animation:none!important}.stock{opacity:0}.gaming{opacity:1}"
        let html = """
        <!doctype html><html><head><meta name="viewport" content="width=device-width,initial-scale=1"><style>html,body{margin:0;width:100%;height:100%;overflow:hidden}svg{display:block;width:100%;height:100%}\(motionCSS)</style></head><body>\(svg)</body></html>
        """
        view.loadHTMLString(html, baseURL: nil)
    }
    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.stopLoading()
        uiView.loadHTMLString("", baseURL: nil)
    }
}
