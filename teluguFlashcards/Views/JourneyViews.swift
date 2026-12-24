import SwiftUI

struct PoemChallengeView: View {
    let poem: Poem
    @Environment(AppModel.self) private var app
    @State private var flipped = false
    @State private var showWords = false
    @State private var passed = false
    @State private var tryAgain = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if passed || app.journey.earned(poem) != nil {
                    Label("Medal earned", systemImage: "medal.fill").font(.title2.bold())
                    Text("\(poem.author) · \(poem.work)")
                    Text("You are ready to read more poetry at this level. Try next:")
                    ForEach(poem.books, id: \.self) { Text($0).bold() }
                    Divider()
                }
                Text(poem.text).font(.title3.bold()).lineSpacing(8)
                if flipped {
                    words
                    Text(poem.bhavam).lineSpacing(6)
                    Button("I know") { app.journey.grade(poem, knows: true); passed = true }
                        .buttonStyle(.borderedProminent).tint(.green)
                    Button("I don't know") {
                        app.journey.grade(poem, knows: false)
                        flipped = false
                        tryAgain = true
                    }
                    .buttonStyle(.bordered)
                } else {
                    DisclosureGroup("Word meanings", isExpanded: $showWords) { words }
                    if tryAgain { Text("Read the words once more, then try again.") }
                    Button("Flip the card") { withAnimation { flipped = true } }
                        .buttonStyle(.borderedProminent)
                }
            }
            .multilineTextAlignment(.center)
            .padding()
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(poem.glosses, id: \.self) { Text("**\($0.word)**: \($0.meaning)") }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MedalsView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        List {
            Section("Medals") {
                ForEach(app.journey.earnedPoems) { poem in
                    NavigationLink {
                        PoemChallengeView(poem: poem)
                    } label: {
                        Label("\(poem.author) · \(poem.work)", systemImage: "medal.fill")
                    }
                }
                if app.journey.earnedPoems.isEmpty { Text("No medals yet") }
            }
            Section("Your traveller") {
                Picker("Avatar", selection: Binding(get: { app.journey.avatar ?? "🚶" },
                                                    set: { app.journey.avatar = $0 })) {
                    ForEach(JourneyStore.avatars, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
            }
        }
        .navigationTitle("Medals")
    }
}
