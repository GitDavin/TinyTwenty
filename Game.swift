import Foundation
import ActivityKit
import WidgetKit

let appGroup = "group.com.example.tinytwenty"

struct GameAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var player: Int = 1
        var rows: [Int] = [-1,-1,-1,-1,-1]
        var score: Int = 0
        var over: Bool = false
    }
}

enum Store {
    static let d = UserDefaults(suiteName: appGroup)!
    static func bestScore(_ id: Int) -> Int { d.integer(forKey: "best.\(id)") }
    static func save(_ id: Int, _ score: Int) { if score > bestScore(id) { d.set(score, forKey: "best.\(id)") } }
    static func record(_ id: Int, _ score: Int) { save(id, score); WidgetCenter.shared.reloadAllTimelines() }
    static var total: Int { (1...20).map { bestScore($0) }.reduce(0, +) }
    static var played: Int { (1...20).filter { bestScore($0) > 0 }.count }
    static var state: GameAttributes.ContentState {
        get {
            guard let data = d.data(forKey: "state"),
                  let s = try? JSONDecoder().decode(GameAttributes.ContentState.self, from: data)
            else { return .init() }
            return s
        }
        set { d.set(try? JSONEncoder().encode(newValue), forKey: "state") }
    }
}

extension GameAttributes.ContentState {
    mutating func step(move: Int) {
        if over { self = .init(); return }
        player = min(2, max(0, player + move))
        let spawn = Int.random(in: 0...3) < 3 ? Int.random(in: 0...2) : -1
        rows = [spawn] + rows.dropLast()
        if rows.last == player { over = true } else { score += 1 }
        Store.save(20, score)
    }
}

@MainActor
func apply(move: Int) async {
    var s = Store.state
    s.step(move: move)
    Store.state = s
    for a in Activity<GameAttributes>.activities {
        await a.update(ActivityContent(state: s, staleDate: nil))
    }
    WidgetCenter.shared.reloadAllTimelines()
}
