import AppIntents

struct MoveLeftIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Left"
    func perform() async throws -> some IntentResult { await apply(move: -1); return .result() }
}
struct MoveRightIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Right"
    func perform() async throws -> some IntentResult { await apply(move: 1); return .result() }
}
