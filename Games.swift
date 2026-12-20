import SwiftUI
import ActivityKit

struct GameInfo: Identifiable {
    let id: Int
    let name: String
    let icon: String
    let blurb: String
    var timed = true
    let make: (Binding<Int>) -> AnyView
}

func choice(_ f: @escaping () -> Round) -> (Binding<Int>) -> AnyView {
    { AnyView(ChoiceGame(score: $0, make: f)) }
}

let catalog: [GameInfo] = [
    .init(id: 1, name: "Tap Rush", icon: "👆", blurb: "Tap as fast as you can", make: { AnyView(TapRush(score: $0)) }),
    .init(id: 2, name: "Target Pop", icon: "🎯", blurb: "Hit the moving target", make: { AnyView(TargetPop(score: $0)) }),
    .init(id: 3, name: "Ink Clash", icon: "🎨", blurb: "Does the ink match the word?", make: choice(Rounds.inkClash)),
    .init(id: 4, name: "Math Blitz", icon: "➕", blurb: "Quick sums", make: choice(Rounds.mathBlitz)),
    .init(id: 5, name: "Odd One Out", icon: "🍏", blurb: "Spot the different emoji", make: { AnyView(OddOneOut(score: $0)) }),
    .init(id: 6, name: "Bigger Number", icon: "🔢", blurb: "Tap the larger number", make: choice(Rounds.bigger)),
    .init(id: 7, name: "Whack-a-Mole", icon: "🐹", blurb: "Bonk the mole", make: { AnyView(WhackAMole(score: $0)) }),
    .init(id: 8, name: "Opposite Day", icon: "↔️", blurb: "Tap the opposite direction", make: choice(Rounds.opposite)),
    .init(id: 9, name: "Even or Odd", icon: "🎲", blurb: "Is the number even?", make: choice(Rounds.evenOdd)),
    .init(id: 10, name: "Prime Time", icon: "🧮", blurb: "Prime or not?", make: choice(Rounds.prime)),
    .init(id: 11, name: "Bubble Burst", icon: "🫧", blurb: "Small bubbles = 3 points", make: { AnyView(BubbleBurst(score: $0)) }),
    .init(id: 12, name: "Green Light", icon: "🚦", blurb: "Tap on green only", make: { AnyView(GreenLight(score: $0)) }),
    .init(id: 13, name: "Emoji Hunt", icon: "🔎", blurb: "Find the target emoji", make: choice(Rounds.emojiHunt)),
    .init(id: 14, name: "Shade Spotter", icon: "🌗", blurb: "Find the darker tile", make: { AnyView(ShadeSpotter(score: $0)) }),
    .init(id: 15, name: "Star Count", icon: "⭐️", blurb: "How many stars?", make: choice(Rounds.starCount)),
    .init(id: 16, name: "Slider Aim", icon: "🎚️", blurb: "Land within 4 of the target", make: { AnyView(SliderAim(score: $0)) }),
    .init(id: 17, name: "Double Dice", icon: "🎰", blurb: "Spot the doubles", make: choice(Rounds.doubles)),
    .init(id: 18, name: "Perfect Timing", icon: "⏱️", blurb: "Stop in the green", make: { AnyView(PerfectTiming(score: $0)) }),
    .init(id: 19, name: "Rock Paper Win", icon: "✌️", blurb: "Beat the opponent's move", make: choice(Rounds.rps)),
    .init(id: 20, name: "Dodge Island", icon: "🚀", blurb: "Also plays in the Dynamic Island", timed: false, make: { AnyView(DodgeGame(score: $0)) }),
]

// MARK: Multiple-choice engine
struct Round { var prompt: AnyView; var options: [String]; var answer: Int }

struct ChoiceGame: View {
    @Binding var score: Int
    let make: () -> Round
    @State private var r: Round?
    var body: some View {
        VStack(spacing: 14) {
            if let r {
                r.prompt.frame(height: 150)
                ForEach(r.options.indices, id: \.self) { i in
                    Button { pick(i) } label: { Text(r.options[i]).frame(maxWidth: 260) }
                        .buttonStyle(.borderedProminent).font(.title2)
                }
            }
        }.onAppear { r = make() }
    }
    func pick(_ i: Int) {
        guard let r else { return }
        if i == r.answer { score += 1 } else { score = max(0, score - 1) }
        self.r = make()
    }
}

enum Rounds {
    static func big(_ t: String) -> AnyView { AnyView(Text(t).font(.system(size: 64, weight: .black))) }
    static func mix(_ correct: String, _ wrong: [String]) -> ([String], Int) {
        var o = wrong + [correct]; o.shuffle(); return (o, o.firstIndex(of: correct)!)
    }
    static func inkClash() -> Round {
        let names = ["RED", "BLUE", "GREEN", "YELLOW"]
        let cols: [Color] = [.red, .blue, .green, .yellow]
        let n = Int.random(in: 0..<4)
        let c = Bool.random() ? n : Int.random(in: 0..<4)
        return Round(prompt: AnyView(Text(names[n]).font(.system(size: 60, weight: .black)).foregroundStyle(cols[c])),
                     options: ["Match", "No match"], answer: n == c ? 0 : 1)
    }
    static func mathBlitz() -> Round {
        let a = Int.random(in: 2...20), b = Int.random(in: 2...20), s = a + b
        let wrong = [s + 1, s - 1, s + 10, s - 2].shuffled().prefix(2).map { String($0) }
        let (o, i) = mix(String(s), wrong)
        return Round(prompt: big("\(a) + \(b)"), options: o, answer: i)
    }
    static func bigger() -> Round {
        let a = Int.random(in: 10...99)
        var b = Int.random(in: 10...99); while b == a { b = Int.random(in: 10...99) }
        return Round(prompt: big("\(a)  vs  \(b)"), options: [String(a), String(b)], answer: a > b ? 0 : 1)
    }
    static func opposite() -> Round {
        let left = Bool.random()
        return Round(prompt: big(left ? "⬅️" : "➡️"), options: ["Left", "Right"], answer: left ? 1 : 0)
    }
    static func evenOdd() -> Round {
        let n = Int.random(in: 1...99)
        return Round(prompt: big("\(n)"), options: ["Even", "Odd"], answer: n % 2 == 0 ? 0 : 1)
    }
    static func prime() -> Round {
        let n = Int.random(in: 2...30)
        let p = (2..<n).allSatisfy { n % $0 != 0 }
        return Round(prompt: big("\(n)"), options: ["Prime", "Not prime"], answer: p ? 0 : 1)
    }
    static func emojiHunt() -> Round {
        let pool = ["🐙", "🦊", "🐸", "🍕", "🚀", "🎸", "🌵", "🍩", "🐼", "⚽️"]
        let t = pool.randomElement()!
        let (o, i) = mix(t, Array(pool.filter { $0 != t }.shuffled().prefix(3)))
        return Round(prompt: big("Find \(t)"), options: o, answer: i)
    }
    static func starCount() -> Round {
        let n = Int.random(in: 1...8)
        let (o, i) = mix(String(n), [String(n + 1), String(n == 1 ? 3 : n - 1)])
        return Round(prompt: AnyView(Text(String(repeating: "⭐️", count: n)).font(.system(size: 36))), options: o, answer: i)
    }
    static func doubles() -> Round {
        let die = ["⚀", "⚁", "⚂", "⚃", "⚄", "⚅"]
        let a = Int.random(in: 0..<6)
        let b = Int.random(in: 0..<3) == 0 ? a : Int.random(in: 0..<6)
        return Round(prompt: big("\(die[a]) \(die[b])"), options: ["Doubles", "Not doubles"], answer: a == b ? 0 : 1)
    }
    static func rps() -> Round {
        let m = ["✊", "✋", "✌️"]
        let opp = Int.random(in: 0..<3)
        return Round(prompt: big(m[opp]), options: m, answer: (opp + 1) % 3)
    }
}

// MARK: Action games
struct TapRush: View {
    @Binding var score: Int
    var body: some View {
        Button { score += 1 } label: {
            Circle().fill(.orange).frame(width: 230, height: 230)
                .overlay(Text("TAP!").font(.largeTitle.bold()).foregroundStyle(.white))
        }.buttonStyle(.plain)
    }
}

struct TargetPop: View {
    @Binding var score: Int
    @State private var p = CGPoint(x: 0.5, y: 0.5)
    var body: some View {
        GeometryReader { g in
            Circle().fill(.pink).frame(width: 70, height: 70)
                .overlay(Text("🎯").font(.largeTitle))
                .position(x: p.x * g.size.width, y: p.y * g.size.height)
                .onTapGesture {
                    score += 1
                    p = CGPoint(x: .random(in: 0.15...0.85), y: .random(in: 0.12...0.88))
                }
        }.frame(height: 420)
    }
}

struct OddOneOut: View {
    @Binding var score: Int
    static let pairs = [("🍎", "🍏"), ("😀", "😃"), ("🐶", "🐕"), ("🌕", "🌖"), ("🕐", "🕑"), ("🔵", "🟣")]
    @State private var pair = ("🍎", "🍏")
    @State private var odd = 0
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
            ForEach(0..<16, id: \.self) { i in
                Text(i == odd ? pair.1 : pair.0).font(.system(size: 44))
                    .onTapGesture { tap(i) }
            }
        }.padding().onAppear { roll() }
    }
    func tap(_ i: Int) { if i == odd { score += 1 } else { score = max(0, score - 1) }; roll() }
    func roll() { pair = Self.pairs.randomElement()!; odd = .random(in: 0..<16) }
}

struct WhackAMole: View {
    @Binding var score: Int
    @State private var mole = 4
    let t = Timer.publish(every: 0.7, on: .main, in: .common).autoconnect()
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
            ForEach(0..<9, id: \.self) { i in
                ZStack {
                    Circle().fill(Color.brown.opacity(0.4))
                    if i == mole { Text("🐹").font(.system(size: 50)) }
                }
                .frame(height: 90).contentShape(Circle())
                .onTapGesture {
                    if i == mole { score += 1; mole = (mole + Int.random(in: 1..<9)) % 9 }
                    else { score = max(0, score - 1) }
                }
            }
        }.padding().onReceive(t) { _ in mole = Int.random(in: 0..<9) }
    }
}

struct Bubble: Identifiable {
    let id = UUID()
    var x = Double.random(in: 0.12...0.88)
    var y = Double.random(in: 0.1...0.9)
    var d = CGFloat.random(in: 40...90)
}
struct BubbleBurst: View {
    @Binding var score: Int
    @State private var bs = (0..<6).map { _ in Bubble() }
    var body: some View {
        GeometryReader { g in
            ForEach(bs) { b in
                Circle().fill(Color.cyan.opacity(0.6))
                    .overlay(Circle().stroke(.white, lineWidth: 2))
                    .frame(width: b.d, height: b.d)
                    .position(x: b.x * g.size.width, y: b.y * g.size.height)
                    .onTapGesture {
                        score += (b.d < 60 ? 3 : 1)
                        if let i = bs.firstIndex(where: { $0.id == b.id }) { bs[i] = Bubble() }
                    }
            }
        }.frame(height: 420)
    }
}

struct GreenLight: View {
    @Binding var score: Int
    @State private var green = true
    let t = Timer.publish(every: 0.8, on: .main, in: .common).autoconnect()
    var body: some View {
        Button {
            if green { score += 1 } else { score = max(0, score - 1) }
        } label: {
            Circle().fill(green ? Color.green : Color.red).frame(width: 230, height: 230)
                .overlay(Text(green ? "GO!" : "WAIT").font(.largeTitle.bold()).foregroundStyle(.white))
        }.buttonStyle(.plain).onReceive(t) { _ in green = Bool.random() }
    }
}

struct ShadeSpotter: View {
    @Binding var score: Int
    @State private var hue = 0.5
    @State private var odd = 0
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
            ForEach(0..<9, id: \.self) { i in
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hue: hue, saturation: 0.7, brightness: i == odd ? 0.68 : 0.85))
                    .frame(height: 90)
                    .onTapGesture {
                        if i == odd { score += 1 } else { score = max(0, score - 1) }
                        roll()
                    }
            }
        }.padding().onAppear { roll() }
    }
    func roll() { hue = .random(in: 0...1); odd = .random(in: 0..<9) }
}

struct SliderAim: View {
    @Binding var score: Int
    @State private var target = 50
    @State private var v = 0.0
    var body: some View {
        VStack(spacing: 20) {
            Text("Hit \(target)").font(.system(size: 50, weight: .black))
            Text("\(Int(v))").font(.title.monospacedDigit())
            Slider(value: $v, in: 0...100).padding()
            Button("LOCK") {
                if abs(v - Double(target)) <= 4 { score += 1 } else { score = max(0, score - 1) }
                target = .random(in: 5...95)
            }.buttonStyle(.borderedProminent).font(.title)
        }.onAppear { target = .random(in: 5...95) }
    }
}

struct PerfectTiming: View {
    @Binding var score: Int
    var body: some View {
        VStack(spacing: 30) {
            TimelineView(.animation) { ctx in
                let x = sin(ctx.date.timeIntervalSinceReferenceDate * 3.5)
                ZStack {
                    Capsule().fill(Color.gray.opacity(0.3)).frame(width: 280, height: 24)
                    Capsule().fill(Color.green.opacity(0.7)).frame(width: 50, height: 24)
                    Circle().fill(.white).frame(width: 30, height: 30).offset(x: x * 125)
                }
            }
            Button("STOP") {
                let x = sin(Date().timeIntervalSinceReferenceDate * 3.5)
                if abs(x) < 0.2 { score += 1 } else { score = max(0, score - 1) }
            }.buttonStyle(.borderedProminent).font(.title)
        }
    }
}

// MARK: Dodge Island (also runs in the Dynamic Island)
struct DodgeGame: View {
    @Binding var score: Int
    @State private var s = GameAttributes.ContentState()
    var body: some View {
        VStack(spacing: 14) {
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(0..<5, id: \.self) { r in
                    GridRow { ForEach(0..<3, id: \.self) { c in
                        RoundedRectangle(cornerRadius: 10)
                            .fill(s.rows[r] == c ? Color.red.opacity(0.8) : Color.gray.opacity(0.2))
                            .frame(width: 70, height: 44)
                            .overlay(Text(s.rows[r] == c ? "🪨" : ""))
                    }}
                }
                GridRow { ForEach(0..<3, id: \.self) { c in
                    Text(s.player == c ? (s.over ? "💥" : "🚀") : "")
                        .font(.largeTitle).frame(width: 70, height: 44)
                }}
            }
            Text(s.over ? "Game over. Move to restart." : " ").font(.footnote)
            HStack(spacing: 20) {
                Button("◀︎") { go(-1) }.buttonStyle(.borderedProminent)
                Button("▶︎") { go(1) }.buttonStyle(.borderedProminent)
            }.font(.largeTitle)
            Button("Play on Dynamic Island 🏝️") { startActivity() }.buttonStyle(.bordered)
        }
        .onAppear { Store.state = .init(); s = .init(); score = 0 }
    }
    func go(_ m: Int) {
        Task { await apply(move: m); s = Store.state; score = s.score }
    }
    func startActivity() {
        Store.state = .init(); s = .init(); score = 0
        for a in Activity<GameAttributes>.activities { Task { await a.end(nil, dismissalPolicy: .immediate) } }
        _ = try? Activity.request(attributes: GameAttributes(), content: .init(state: s, staleDate: nil))
    }
}
