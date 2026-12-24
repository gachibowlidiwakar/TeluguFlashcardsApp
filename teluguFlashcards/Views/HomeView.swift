import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.colorScheme) private var colorScheme

    /// On when the app is currently showing the dark appearance.
    private var isDark: Binding<Bool> {
        Binding(
            get: { (app.settings.forcedScheme ?? colorScheme) == .dark },
            set: { app.settings.setDark($0) }
        )
    }

    var body: some View {
        NavigationStack {
            JourneyScreen()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        NavigationLink {
                            MedalsView()
                        } label: {
                            Text(app.journey.avatar ?? "🚶")
                        }
                        .accessibilityLabel("Medals and avatar")
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Toggle(isOn: isDark) {
                            Label(Strings.darkMode, systemImage: "moon.fill")
                        }
                        .toggleStyle(.button)
                        .labelStyle(.iconOnly)
                    }
                }
                .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}

/// Second screen: one card per category.
struct CategoryListView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(app.groups) { group in
                    NavigationLink {
                        DeckListView(group: group)
                    } label: {
                        HStack {
                            Text(group.name).font(.title.bold()).lineSpacing(6)
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .padding(.horizontal, 20)
                        .frame(maxWidth: .infinity, minHeight: 110)
                        .background(Color(.secondarySystemBackground),
                                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(Strings.flashcardDecks)
    }
}

/// Third screen: the decks of one category, full width.
struct DeckListView: View {
    let group: DeckGroup
    @Environment(AppModel.self) private var app
    @State private var deckToReset: Deck?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(group.decks) { deck in
                    NavigationLink {
                        StudyView(deck: deck, store: app.store)
                    } label: {
                        DeckTileView(deck: deck)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            deckToReset = deck
                        } label: {
                            Label(Strings.resetDeck, systemImage: "arrow.counterclockwise")
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(group.name)
        .alert(Strings.resetTitle,
               isPresented: Binding(get: { deckToReset != nil },
                                    set: { if !$0 { deckToReset = nil } }),
               presenting: deckToReset) { deck in
            Button(Strings.delete, role: .destructive) {
                app.store.reset(ids: deck.words.map(\.id))
            }
            Button(Strings.cancel, role: .cancel) {}
        } message: { _ in
            Text(Strings.resetMessage)
        }
    }
}
