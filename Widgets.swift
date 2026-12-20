import WidgetKit
import SwiftUI
import AppIntents

@main struct TinyTwentyWidgets: WidgetBundle {
    var body: some Widget { ScoreWidget(); GameLiveActivity() }
}

// MARK: StandBy / Home score widget
struct ScoreEntry: TimelineEntry { let date = Date(); let total: Int; let played: Int }
struct ScoreProvider: TimelineProvider {
    func placeholder(in: Context) -> ScoreEntry { .init(total: 240, played: 12) }
    func getSnapshot(in: Context, completion: @escaping (ScoreEntry) -> Void) { completion(entry()) }
    func getTimeline(in: Context, completion: @escaping (Timeline<ScoreEntry>) -> Void) {
        completion(Timeline(entries: [entry()], policy: .never))
    }
    func entry() -> ScoreEntry { .init(total: Store.total, played: Store.played) }
}
struct ScoreWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "Score", provider: ScoreProvider()) { e in
            VStack {
                Text("TINY TWENTY").font(.caption.bold()).foregroundStyle(.orange)
                Text("\(e.total)").font(.system(size: 56, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.5)
                Text("\(e.played)/20 games played").font(.caption2).foregroundStyle(.secondary)
            }.containerBackground(.black, for: .widget)
        }
        .configurationDisplayName("Tiny Twenty Score")
        .description("Your total best score. Looks great in StandBy.")
        .supportedFamilies([.systemSmall])
    }
}

// MARK: Dynamic Island game
struct Board: View {
    let s: GameAttributes.ContentState
    var body: some View {
        VStack(spacing: 2) {
            ForEach(0..<5, id: \.self) { r in
                HStack(spacing: 2) { ForEach(0..<3, id: \.self) { c in
                    Text(s.rows[r] == c ? "🪨" : "·").frame(width: 28, height: 16)
                }}
            }
            HStack(spacing: 2) { ForEach(0..<3, id: \.self) { c in
                Text(s.player == c ? (s.over ? "💥" : "🚀") : " ").frame(width: 28, height: 16)
            }}
        }.font(.system(size: 13))
    }
}
struct Controls: View {
    var body: some View {
        HStack {
            Button(intent: MoveLeftIntent()) { Image(systemName: "arrow.left.circle.fill").font(.title) }
            Button(intent: MoveRightIntent()) { Image(systemName: "arrow.right.circle.fill").font(.title) }
        }.buttonStyle(.plain)
    }
}
struct GameLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: GameAttributes.self) { ctx in
            HStack { Board(s: ctx.state); Spacer()
                VStack { Text("\(ctx.state.score)").font(.largeTitle.bold()); Controls() } }.padding()
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Board(s: ctx.state) }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(ctx.state.over ? "GAME OVER" : "\(ctx.state.score)").font(.title2.bold())
                }
                DynamicIslandExpandedRegion(.bottom) { Controls() }
            } compactLeading: { Text(ctx.state.over ? "💥" : "🚀")
            } compactTrailing: { Text("\(ctx.state.score)").monospacedDigit()
            } minimal: { Text("\(ctx.state.score)") }
        }
    }
}
