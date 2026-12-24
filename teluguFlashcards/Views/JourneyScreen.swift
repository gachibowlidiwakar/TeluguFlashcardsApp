import SwiftUI

/// A range of rolling hills.
private struct Hills: Shape {
    let base, height, phase: Double

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: r.maxY))
        for i in 0...60 {
            let t = Double(i) / 60
            let y = base - height * (sin(t * 7 + phase) + 0.4 * sin(t * 17 + phase)) / 1.4
            p.addLine(to: CGPoint(x: r.width * t, y: r.height * y))
        }
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct JourneyScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(\.colorScheme) private var scheme

    private var fraction: Double {
        let words = app.groups.flatMap(\.decks).flatMap(\.words)
        let done = words.filter { app.store.progress(for: $0.id).queue == .mastered }.count
        return Double(done) / Double(max(words.count, 1))
    }

    /// Position on the winding trail, 0 = start (bottom), 1 = summit.
    private func point(_ t: Double, in size: CGSize) -> CGPoint {
        CGPoint(x: size.width * (0.5 + 0.28 * sin(t * .pi * 3)),
                y: size.height * (0.82 - 0.62 * t))
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                scenery(size)
                Path { p in
                    p.move(to: point(0, in: size))
                    for i in 1...100 { p.addLine(to: point(Double(i) / 100, in: size)) }
                }
                .stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [1, 14]))

                ForEach(Array(app.journey.poems.enumerated()), id: \.element.id) { i, poem in
                    node(poem)
                        .position(point(Double(i + 1) / Double(app.journey.poems.count), in: size))
                }

                Text(app.journey.avatar ?? "🚶")
                    .font(.system(size: 44))
                    .shadow(radius: 4)
                    .position(point(fraction, in: size))
                    .offset(x: -30, y: -20)   // stands beside the trail, clear of the nodes
                    .accessibilityLabel("Journey \(Int(fraction * 100)) percent complete")
            }
        }
        .safeAreaInset(edge: .bottom) {
            NavigationLink {
                CategoryListView()
            } label: {
                HStack {
                    Text(Strings.flashcardDecks)
                    Image(systemName: "arrow.right")
                }
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .shadow(radius: 3)
                .frame(minHeight: 48)
            }
            .buttonStyle(.plain)
        }
        .background {
            LinearGradient(colors: sky, startPoint: .top, endPoint: .bottom).ignoresSafeArea()
        }
    }

    private var sky: [Color] {
        scheme == .dark
            ? [Color(red: 0.04, green: 0.05, blue: 0.16), Color(red: 0.25, green: 0.18, blue: 0.40)]
            : [Color(red: 0.38, green: 0.55, blue: 0.80), Color(red: 0.99, green: 0.76, blue: 0.55)]
    }

    private func scenery(_ size: CGSize) -> some View {
        ZStack {
            Circle()   // sun by day, moon by night
                .fill(scheme == .dark ? Color(white: 0.92) : Color(red: 1, green: 0.91, blue: 0.64))
                .frame(width: 80, height: 80)
                .shadow(color: .white.opacity(0.7), radius: 30)
                .position(x: size.width * 0.78, y: size.height * 0.1)
            Hills(base: 0.42, height: 0.07, phase: 1).fill(Color.indigo.opacity(0.35))
            Hills(base: 0.62, height: 0.06, phase: 3).fill(Color(red: 0.20, green: 0.42, blue: 0.45).opacity(0.85))
            Hills(base: 0.82, height: 0.04, phase: 5).fill(Color(red: 0.09, green: 0.25, blue: 0.23))
        }
        .ignoresSafeArea(edges: .bottom)
        .accessibilityHidden(true)
    }

    private func node(_ poem: Poem) -> some View {
        let open = app.journey.isUnlocked(poem, groups: app.groups, store: app.store)
        return NavigationLink {
            PoemChallengeView(poem: poem)
        } label: {
            Image(systemName: app.journey.earned(poem) != nil ? "medal.fill" : open ? "scroll.fill" : "lock.fill")
                .font(.title2)
                .foregroundStyle(open ? .orange : .gray)
                .frame(width: 54, height: 54)
                .background(.white, in: Circle())
                .shadow(radius: 4)
        }
        .disabled(!open)
        .accessibilityLabel("\(poem.level) poem, \(open ? "unlocked" : "locked")")
    }
}
