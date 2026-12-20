import SwiftUI

@main struct TinyTwentyApp: App {
    var body: some Scene { WindowGroup { HomeView() } }
}

struct HomeView: View {
    @State private var refresh = 0
    var body: some View {
        let _ = refresh
        NavigationStack {
            List {
                Section { Text("⭐️ Total \(Store.total)   ·   \(Store.played)/20 played")
                    .font(.headline.monospacedDigit()) }
                ForEach(catalog) { g in
                    NavigationLink { Shell(g: g) } label: {
                        HStack(spacing: 14) {
                            Text(g.icon).font(.largeTitle)
                            VStack(alignment: .leading) {
                                Text("\(g.id). \(g.name)").font(.headline)
                                Text(g.blurb).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(Store.bestScore(g.id))").font(.title3.bold().monospacedDigit())
                        }
                    }
                }
            }
            .navigationTitle("Tiny Twenty")
            .onAppear { refresh += 1 }
        }
    }
}

struct Shell: View {
    let g: GameInfo
    @State private var score = 0
    @State private var left = 20
    @State private var running = false
    @State private var done = false
    let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack {
            HStack {
                Text("Score \(score)").font(.title2.bold().monospacedDigit())
                Spacer()
                if g.timed { Text("\(left)s").font(.title2.bold().monospacedDigit()) }
                else { Text("Best \(Store.bestScore(g.id))").font(.title3.monospacedDigit()) }
            }.padding(.horizontal)
            Spacer()
            if running || !g.timed {
                g.make($score)
            } else {
                VStack(spacing: 14) {
                    Text(g.icon).font(.system(size: 80))
                    if done {
                        Text("Time! Score \(score)").font(.title.bold())
                        Text("Best \(Store.bestScore(g.id))").foregroundStyle(.secondary)
                    } else {
                        Text(g.name).font(.largeTitle.bold())
                        Text("20 seconds. \(g.blurb)").foregroundStyle(.secondary)
                    }
                    Button(done ? "Play again" : "Start") { start() }
                        .buttonStyle(.borderedProminent).font(.title2)
                }
            }
            Spacer()
        }
        .navigationTitle(g.name).navigationBarTitleDisplayMode(.inline)
        .onReceive(tick) { _ in
            guard running, g.timed else { return }
            left -= 1
            if left <= 0 { running = false; done = true; Store.record(g.id, score) }
        }
        .onDisappear { Store.record(g.id, score) }
    }
    func start() { score = 0; left = 20; done = false; running = true }
}
