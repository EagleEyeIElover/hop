// Hop: a cartoon loading timeline that lives next to the MacBook notch.
import AppKit
import CoreAudio
import SwiftUI

let channel = Notification.Name("local.hop.event")
let bundleID = "local.hop"

// MARK: - Kinds (edit here to add your own)

struct Kind {
    let from, to, running, done: String   // from/to are names in `sprites`
    var words = false                     // agent work: XQC paces until the reply is finished
    var party = false                     // big banner + confetti
}

let kinds: [String: Kind] = [
    "push":    Kind(from: "laptop", to: "cloud",  running: "pushing",    done: "PUSHED!", party: true),
    "pull":    Kind(from: "cloud",  to: "laptop", running: "pulling",    done: "PULLED!"),
    "merge":   Kind(from: "branch", to: "tree",   running: "merging",    done: "MERGED!"),
    "build":   Kind(from: "hammer", to: "box",    running: "building",   done: "BUILT!"),
    "test":    Kind(from: "flask",  to: "check",  running: "testing",    done: "PASSED!"),
    "commit":  Kind(from: "pencil", to: "disk",   running: "saving",     done: "SAVED!"),
    "clone":   Kind(from: "box",    to: "folder", running: "cloning",    done: "CLONED!"),
    "install": Kind(from: "arrow",  to: "box",    running: "installing", done: "INSTALLED!"),
    "task":    Kind(from: "egg",    to: "flag",   running: "working",    done: "DONE!", words: true),
]

// MARK: - Pixel art ("#" = ink, "+" = mid tone, "o" = light tone)

func art(_ s: String) -> [[Double]] {
    s.split(separator: "/").map { $0.map { $0 == "#" ? 1 : $0 == "+" ? 0.55 : $0 == "o" ? 0.22 : 0 } }
}

let sprites: [String: [[Double]]] = [
    "laptop": art(".........../.#########./.#.......#./.#.......#./.#.......#./.#########./.........../###########/.#########."),
    "cloud":  art("............/.....###..../....#...#.../..###....#../.#........#./#..........#/#..........#/.##########."),
    "branch": art(".##....##./#..#..#..#/.##....##./.#.....#../.#....#.../.#..##..../.###....../.#......../###......./###......."),
    "tree":   art("....###..../..#######../.#########./###########/###########/.#########./...#####.../....###..../....###..../..#######.."),
    "hammer": art(".#######../#########./###..###../.....##.../.....##.../.....##.../.....##.../.....##.../....####.."),
    "box":    art("...#####.../.##..#..##./#....#....#/###########/#....#....#/#....#....#/#....#....#/.##..#..##./...#####..."),
    "flask":  art("..#####../...#.#.../...#.#.../...#.#.../..#...#../.#.....#./.#######./#########/#########"),
    "check":  art("........../.........#/........##/.......##./##....##../###..##.../.#####..../..###...../...#......"),
    "pencil": art("......###./.....#.###/....#.#.##/...#.#.##./..#.#.##../.#.#.##.../.##.##..../.####...../###......./##........"),
    "disk":   art("########../#.####.##./#.####.###/#.####...#/#........#/#.######.#/#.#....#.#/#.#....#.#/##########"),
    "folder": art("####....../#...#...../##########/#........#/#........#/#........#/#........#/##########"),
    "arrow":  art("...###.../...###.../...###.../#########/.#######./..#####../...###.../....#..../#########"),
    "egg":    art("...###.../..#...#../.#.....#./.#..#..#./#..#.#..#/#.......#/#.......#/.#.....#./..#####.."),
    "flag":   art("##......./########./##.##.##./#####.##./##.##.##./########./##......./##......./##......./####....."),
]

// Mini XQC, screaming, traced from a reference photo. 1 = black ... 7 = white.
func shade(_ rows: [String]) -> [[Double]] {
    // Two-bit look: whatever is typed in collapses to four greys.
    let four: [Double] = [0, 1, 1, 3, 3, 5, 5, 7]
    return rows.map { $0.map { four[$0.wholeNumberValue ?? 0] } }
}
let head = shade([
    "............................................",
    "....................11111111................",
    "................11116666666611..............",
    "..............1166666667766666111...........",
    "............11566166777777766666611.........",
    "...........1553111177663333333666661........",
    ".........11311111666633333666666666611......",
    "........1431111755533336656655663333331.....",
    ".......1411114455533355556655643333333311...",
    "......131113334553355555533355422223343331..",
    ".....1311133345533444455334555277772265331..",
    ".....121123334533444454333566277777771......",
    "....13112333355344445443355662777777771.....",
    "...1411333333534444544334566677777777771....",
    "...13113333335344455433745662777777777771...",
    "...131133343334445554337566621177777777771..",
    "..13211113434444555533345666211111777777711.",
    "...111111144444555553344561.171111111777111.",
    "..1111111114444555543344666177777711117111..",
    "..1111441113344445543344666277777777777771..",
    "..1111114111344445543444666277722277777721..",
    "..1114114111444434443444656277722277777771..",
    "..11141111114544344434445566277777777777771.",
    "..11111111114543344334345566277777777777771.",
    "..111141411134433443333455552777777777777771",
    ".1311114111144333443333444552777777733377771",
    ".132111111144333444333333452777777777333331.",
    ".13211111113333343333333345277777777777731..",
    "122232111122333333223333344277777771111171..",
    "..1232212222232322223333342777777111777711..",
    "1111222222222222222231.11.1777711177777771..",
    "111112222222222222221..1417777711111111111..",
    "111111233321.1222222311444477771111111111...",
    "1111111233321.122444444444477771111111111...",
    "11111111233321424444444444477771111111111...",
    "1111111112231144444444444444777711144411....",
    "1111111111111114444444444444477711144411....",
    "111111111111111444444444444447777111411.....",
    "11111111111111114444444444444477771111......",
    "1111111111111111144444444444444777771.......",
    "11111111111111111114444444444444441.........",
    "11111111111111111111111144444441............",
    "111111111111111111111111111.................",
    "11111111111111111111111111111...............",
])
let legsA = shade([
    "...........1551.............155551..........",
    "..........155551...........15577551.........",
    ".........15577551.........1555555551........",
    "........1555555551........1666666661........",
    "........1666666661.........11111111.........",
    ".........11111111...........................",
])
let legsB = shade([
    "...............155551....1551...............",
    "..............15577551..155551..............",
    ".............155555555115577551.............",
    ".............1666666661555555551............",
    "..............111111111666666661............",
    ".......................11111111.............",
])
let sneaker = shade([
    "...1551...", "..155551..", ".15577551.", "1555555551", "1666666661", ".11111111.",
])
let shades: [Double] = [0, 0.10, 0.24, 0.43, 0.60, 0.74, 0.86, 0.97]

// A sprite as an image, so fine detail scales down smoothly in the menu bar.
func bitmap(_ rows: [[Double]]) -> CGImage {
    let w = rows[0].count, h = rows.count
    let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    for (y, row) in rows.enumerated() {
        for (x, tone) in row.enumerated() where tone > 0 {
            let v = shades[Int(tone)]
            c.setFillColor(CGColor(srgbRed: v, green: v, blue: v, alpha: 1))
            c.fill(CGRect(x: x, y: h - 1 - y, width: 1, height: 1))
        }
    }
    return c.makeImage()!
}

// Draws a head with its bottom-centre at `at`.
func face(_ ctx: inout GraphicsContext, _ image: CGImage, _ at: CGPoint, size: CGFloat) {
    ctx.draw(Image(decorative: image, scale: 1).interpolation(.high), in: CGRect(x: at.x - size / 2, y: at.y - size, width: size, height: size))
}

// Everyone who can run: XQC plus the ones in Heads.swift.
struct Runner {
    let id, name: String
    let image, ko: CGImage             // the head, and the head knocked out
    init(_ id: String, _ name: String, _ head: [[Double]], eyes: [(Int, Int)]) {
        self.id = id
        self.name = name
        image = bitmap(head)
        var out = head
        let r = head.count / 20
        for (ex, ey) in eyes {                    // crosses over the eyes
            for d in -r...r {
                for (x, y) in [(ex + d, ey + d), (ex + d, ey - d)] where out.indices.contains(y) && out[y].indices.contains(x) {
                    out[y][x] = 1
                }
            }
        }
        ko = bitmap(out)
    }
}
let runners = [Runner("xqc", "XQC", head, eyes: [(30, 21)])]
    + extraRunners.map { Runner($0.id, $0.name, shade($0.rows), eyes: $0.eyes) }
var runner = runners.first { $0.id == UserDefaults.standard.string(forKey: "runner") } ?? runners[0]

// Fixed greys (not menu bar ink), so the face never turns into a negative in dark mode.
func portrait(_ ctx: inout GraphicsContext, _ bits: [[Double]], _ at: CGPoint, unit: CGFloat) {
    let x0 = ((at.x - CGFloat(bits[0].count) * unit / 2) * 2).rounded() / 2
    let y0 = ((at.y - CGFloat(bits.count) * unit) * 2).rounded() / 2
    var paths = Array(repeating: Path(), count: shades.count)
    for (row, line) in bits.enumerated() {
        for (col, v) in line.enumerated() where v > 0 {
            paths[Int(v)].addRect(CGRect(x: x0 + CGFloat(col) * unit, y: y0 + CGFloat(row) * unit, width: unit, height: unit))
        }
    }
    for i in 1..<shades.count { ctx.fill(paths[i], with: .color(Color(white: shades[i]))) }
}

// 5x7 pixel font, one number per row.
let font: [Character: [Int]] = [
    "A": [14,17,17,31,17,17,17], "B": [30,17,17,30,17,17,30], "C": [14,17,16,16,16,17,14],
    "D": [30,17,17,17,17,17,30], "E": [31,16,16,30,16,16,31], "G": [14,17,16,23,17,17,14],
    "H": [17,17,17,31,17,17,17], "I": [14,4,4,4,4,4,14],       "K": [17,18,20,24,20,18,17],
    "L": [16,16,16,16,16,16,31], "M": [17,27,21,21,17,17,17], "N": [17,25,21,19,17,17,17],
    "O": [14,17,17,17,17,17,14], "P": [30,17,17,30,16,16,16], "R": [30,17,17,30,20,18,17],
    "S": [15,16,16,14,1,1,30],   "T": [31,4,4,4,4,4,4],       "U": [17,17,17,17,17,17,14],
    "F": [31,16,16,30,16,16,16], "J": [7,2,2,2,2,18,12],     "Q": [14,17,17,17,21,18,13],
    "X": [17,17,10,4,10,17,17],  "Z": [31,1,2,4,8,16,31],
    "V": [17,17,17,17,17,10,4],  "W": [17,17,17,21,21,27,17], "Y": [17,17,10,4,4,4,4],
    "!": [4,4,4,4,4,0,4],        ".": [0,0,0,0,0,0,4],
]

let hypeWords = [
    "SWARMING", "ZERGING", "GRINDING", "COOKING", "CRANKING", "BLASTING", "RUSHING", "MOBBING", "HUSTLING", "FARMING",
    "RAIDING", "BUZZING", "JUICING", "YOLOING", "SPEEDRUNNING", "SMASHING", "CHARGING", "STORMING", "SURGING", "GOBLINING",
]

// MARK: - State

struct Job {
    var id: String
    var kind: Kind
    var start: Date
    var end: Date? = nil       // when the command finished
    var ok = true
}

let sparkTime = 0.7
let maxSlot: CGFloat = 170       // the timeline never grows past this
let minLeftSlot: CGFloat = 100   // left of the camera needs at least this much
let stepTime = 0.56            // one leap, with no pause between them
let landing = 0.0              // raise to make him rest between leaps
let dashTime = 0.45            // final sprint to the finish
let minRun = 1.4               // so instant commands are still visible

final class Model: ObservableObject {
    @Published var job: Job?
    var working: Set<String> = []      // agent sessions still busy

    // Brings the word animation back after a git or build job has had its turn.
    func resume(now: Date = Date()) -> Bool {
        guard let id = working.first else { return false }
        job = Job(id: id, kind: kinds["task"]!, start: now)
        return true
    }

    func handle(_ action: String, _ kindName: String, _ id: String, now: Date = Date()) {
        let kind = kinds[kindName] ?? kinds["task"]!
        if kind.words {
            if action == "start" { working.insert(id) } else { working.remove(id) }
            let showing = job.map { $0.kind.words && $0.end == nil } ?? false
            if action == "start" {
                if !showing && (job == nil || job!.end != nil) { job = Job(id: id, kind: kind, start: now) }
            } else if working.isEmpty && showing {
                job!.ok = action == "done"
                job!.end = max(now, job!.start.addingTimeInterval(minRun))
            }
            return
        }
        if action == "start" {
            job = Job(id: id, kind: kind, start: now)
            return
        }
        var j = job?.id == id ? job! : Job(id: id, kind: kind, start: now)
        if j.end != nil && job?.id == id { return }
        j.ok = action == "done"
        j.end = max(now, j.start.addingTimeInterval(minRun))
        job = j
    }

    func expired(_ now: Date) -> Bool {
        guard let j = job else { return true }
        guard let end = j.end else { return now.timeIntervalSince(j.start) > (j.kind.words ? 14400 : 1800) }
        return now.timeIntervalSince(end) > dashTime + (j.ok ? sparkTime + 2.3 : 2.0)
    }
}

// MARK: - Drawing

struct Geometry {
    var width: CGFloat         // overlay width
    var notchLeft: CGFloat
    var notchRight: CGFloat
    var barHeight: CGFloat
    var slot: CGFloat          // width of the animation
    var spare: CGFloat = 0     // gap between the camera and the animation, to centre it
    var iconOnly = false                 // no room while sharing: just animate the menu bar icon
    var showcase = false                 // left of the camera, clear of the screen-share badge
    var start: CGFloat { showcase ? notchLeft - spare - slot : notchRight + spare }
    var compact: Bool { slot < 100 }     // squeezed: drop the icons
}

let px: CGFloat = 1.5          // size of one "pixel" in the menu bar

func rnd(_ i: Int, _ salt: Int) -> Double {
    let v = sin(Double(i * 127 + salt * 311)) * 43758.5453
    return v - floor(v)
}

func clamp(_ v: Double) -> Double { min(1, max(0, v)) }
func snap(_ v: CGFloat) -> CGFloat { (v / px).rounded() * px }

// Draw a bitmap with its bottom-centre at `at`.
func blit(_ ctx: inout GraphicsContext, _ bits: [[Double]], _ at: CGPoint, _ color: Color, unit: CGFloat = px) {
    let w = CGFloat(bits.map(\.count).max() ?? 0) * unit
    let x0 = ((at.x - w / 2) * 2).rounded() / 2
    let y0 = ((at.y - CGFloat(bits.count) * unit) * 2).rounded() / 2
    var paths: [Double: Path] = [:]
    for (row, line) in bits.enumerated() {
        for (col, tone) in line.enumerated() where tone > 0 {
            paths[tone, default: Path()].addRect(CGRect(x: x0 + CGFloat(col) * unit, y: y0 + CGFloat(row) * unit, width: unit, height: unit))
        }
    }
    for (tone, path) in paths { ctx.fill(path, with: .color(color.opacity(tone))) }
}

func glyph(_ c: Character) -> [[Double]] {
    (font[c] ?? Array(repeating: 0, count: 7)).map { bits in (0..<5).map { bits & (16 >> $0) != 0 ? 1 : 0 } }
}

func draw(_ screen: inout GraphicsContext, job: Job, geo: Geometry, now: Date, dark: Bool) {
    let ink = Color(white: dark ? 0.68 : 0.33)
    let t = now.timeIntervalSince(job.start)
    let after = job.end.map { now.timeIntervalSince($0) }
    let finishing = (after ?? -1) >= 0
    let arrived = (after ?? -1) >= dashTime
    let boom = (after ?? 0) - dashTime
    let failed = finishing && !job.ok
    let h = geo.barHeight

    // Transparent, and clipped so nothing lands on the neighbouring icons.
    var ctx = screen
    ctx.clip(to: Path(CGRect(x: geo.start, y: 0, width: geo.slot, height: h)))

    // After the sparks, the done word takes over the slot.
    if arrived && job.ok && boom >= sparkTime {
        if job.kind.party { banner(&ctx, job.kind.done, geo: geo, s: boom - sparkTime, ink: ink) }
        else { doneWord(&ctx, job.kind.done, geo: geo, s: boom - sparkTime, ink: ink) }
        return
    }
    if failed { ctx.opacity = clamp((dashTime + 2.0 - after!) / 0.7) }

    let x0 = geo.start + (geo.compact ? 6 : 24)
    let x1 = geo.start + geo.slot - (geo.compact ? 6 : 24)
    let ground = h - 6

    // Laps: off the right edge and back in on the left. A lap is always a whole number of
    // leaps, so he keeps crossing at any width. He stops advancing once a git or build job ends.
    let tau = job.kind.words ? t : min(now, job.end ?? now).timeIntervalSince(job.start)
    let lap = geo.slot + 32
    let leaps = max(3, (lap / 64).rounded())
    let steps = tau / stepTime
    let glide = clamp((steps - floor(steps) - landing) / (1 - landing))
    let travelled = CGFloat(floor(steps) + glide) * (lap / leaps)
    let dotX = geo.start - 16 + travelled.truncatingRemainder(dividingBy: lap)

    // Words rolling on a drum behind him, for every trip from A to B.
    if !finishing {
        let turn = t / 1.4
        let f = turn - floor(turn)
        let a = (f < 0.2 ? 1 - f / 0.2 : f > 0.8 ? -(f - 0.8) / 0.2 : 0) * .pi / 2
        let word = hypeWords[Int(turn) % hypeWords.count]
        let unit = min(2, (x1 - x0) / CGFloat(6 * word.count - 1))
        var drum = ctx
        drum.translateBy(x: (x0 + x1) / 2, y: h / 2 + sin(a) * 14)
        drum.scaleBy(x: 1, y: max(0.05, cos(a)))
        for (i, ch) in word.enumerated() where unit >= 0.75 {
            let x = (CGFloat(i) - CGFloat(word.count - 1) / 2) * 6 * unit
            blit(&drum, glyph(ch), CGPoint(x: x, y: 3.5 * unit), ink.opacity(0.55 * cos(a)), unit: unit)
        }
    }

    let beat = (t / stepTime).truncatingRemainder(dividingBy: 1)
    let press = arrived || failed ? 0 : max(0, 1 - min(beat, 1 - beat) / 0.15)
    var sag = press * 4
    if arrived { sag = sin(boom * 40) * 5 * exp(-boom * 5) }
    if failed { sag = min(1, after! * 4) * 4 }

    // The slinging ground line, drawn as pixels, with pebbles underneath.
    let anchor = arrived ? (x0 + x1) / 2 : min(x1, max(x0, dotX))
    var line = Path()
    var x = x0
    while x <= x1 {
        let k = x < anchor ? (x - x0) / max(1, anchor - x0) : (x1 - x) / max(1, x1 - anchor)
        let y = snap(ground + sag * k * (2 - k))
        if !(failed && abs(x - dotX) < 9) {
            line.addRect(CGRect(x: x, y: y, width: px, height: px))
        }
        x += px
    }
    ctx.fill(line, with: .color(ink))

    // Start and destination icons.
    let bonk = arrived && job.ok && boom < 0.6 ? abs(sin(boom * 16)) * 6 * (1 - boom / 0.6) : 0
    if !geo.compact {
        blit(&ctx, sprites[job.kind.from]!, CGPoint(x: geo.start + 12, y: ground + 2), ink)
        blit(&ctx, sprites[job.kind.to]!, CGPoint(x: x1 + 12, y: ground + 2 - bonk), ink)
    }

    // The runner, taking huge cartoon strides.
    if failed {
        portrait(&ctx, legsA, CGPoint(x: dotX, y: ground + sag + 1), unit: 0.5)
        face(&ctx, runner.ko, CGPoint(x: dotX, y: ground + sag - 2), size: 22)
    } else {
        let settle = arrived ? clamp(boom / 0.3) : 0
        let at = job.kind.words ? dotX : dotX + ((x0 + x1) / 2 - dotX) * settle
        let feetY: CGFloat = arrived ? ground : ground + CGFloat(sag)
        stride(&ctx, at: CGPoint(x: at, y: feetY + 1),
               steps: arrived && !job.kind.words ? nil : t / stepTime)
    }

    // Pixel sparks.
    if arrived && job.ok && boom < 1.0 {
        let origin = CGPoint(x: x1 + 12, y: h / 2)
        var sparks = Path()
        for i in 0..<34 {
            let a = rnd(i, 1) * .pi * 1.6 - .pi * 0.3
            let v = 25 + rnd(i, 2) * 70
            let size = boom < 0.6 ? px * 2 : px
            sparks.addRect(CGRect(x: snap(origin.x + cos(a) * v * boom),
                                  y: snap(origin.y + sin(a) * v * boom + 190 * boom * boom),
                                  width: size, height: size))
        }
        ctx.fill(sparks, with: .color(ink))
    }

}

// `steps` counts leaps taken; nil means standing still.
func stride(_ ctx: inout GraphicsContext, at: CGPoint, steps: Double?) {
    var height = 0.0, air = 0.0, lead = 0
    if let steps {
        let beat = steps - floor(steps)
        air = beat < landing ? 0 : sin((beat - landing) / (1 - landing) * .pi)
        height = air * 4          // more than this and the hair leaves the screen
        lead = Int(floor(steps)) % 2
    }
    let squat = steps != nil && air == 0 ? 1.0 : 0
    let hip = CGPoint(x: at.x, y: at.y - 4.5 - height + squat)
    let feet: [CGPoint] = [0, 1].map { i in
        let side: Double = i == lead ? 1 : -1
        return CGPoint(x: at.x + side * (4 + air * 8), y: at.y - height * 0.7 - (side < 0 ? air * 2 : 0))
    }
    for foot in feet {                                   // long bendy legs, behind the head
        var leg = Path()
        leg.move(to: hip)
        leg.addQuadCurve(to: CGPoint(x: foot.x, y: foot.y - 2),
                         control: CGPoint(x: (hip.x + foot.x) / 2 + 3, y: (hip.y + foot.y) / 2))
        ctx.stroke(leg, with: .color(Color(white: 0.1)), style: StrokeStyle(lineWidth: 2.8, lineCap: .round))
        ctx.stroke(leg, with: .color(Color(white: 0.74)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
    }
    face(&ctx, runner.image, CGPoint(x: at.x, y: hip.y + 1), size: 17.6)
    for foot in feet { portrait(&ctx, sneaker, CGPoint(x: foot.x + 1.5, y: foot.y + 0.5), unit: 0.75) }
}

// How far to shift a word so its ink, not its letter cells, sits in the middle.
func inkOffset(_ word: String) -> CGFloat {
    func blank(_ c: Character?) -> CGFloat { c == "!" || c == "." ? 2 : 0 }
    return (blank(word.last) - blank(word.first)) / 2
}

// Pops up, holds, then fades away.
func doneWord(_ ctx: inout GraphicsContext, _ word: String, geo: Geometry, s: Double, ink: Color) {
    let n = CGFloat(word.count)
    let unit = max(0.5, min(3, ((geo.slot - 8) / (6 * n - 1) * 2).rounded(.down) / 2))
    ctx.opacity = clamp(s / 0.15) * clamp((2.2 - s) / 0.9)
    let pop = s < 0.3 ? 1 + sin(s / 0.3 * .pi) * 0.2 : 1
    ctx.translateBy(x: geo.start + geo.slot / 2, y: geo.barHeight / 2)
    ctx.scaleBy(x: pop, y: pop)
    for (i, ch) in word.enumerated() {
        let x = (CGFloat(i) - (n - 1) / 2) * 6 * unit + inkOffset(word) * unit
        blit(&ctx, glyph(ch), CGPoint(x: x, y: 3.5 * unit), ink, unit: unit)
    }
}

// Falls in from the top of the menu bar, lands, then fades away.
func banner(_ ctx: inout GraphicsContext, _ word: String, geo: Geometry, s: Double, ink: Color) {
    let h = geo.barHeight
    let cx = geo.start + geo.slot / 2
    var y = h / 2
    if s < 0.3 {
        y -= h * (1 - pow(s / 0.3, 2))
    } else if s < 0.6 {
        y -= abs(sin((s - 0.3) / 0.3 * .pi)) * 4
    }
    ctx.opacity = clamp((2.2 - s) / 0.9)

    // A few flecks of confetti, kept inside the slot.
    for i in 0..<40 {
        let age = s - 0.25 - rnd(i, 4) * 0.8
        if age < 0 { continue }
        let x = geo.start + rnd(i, 5) * geo.slot
        ctx.fill(Path(CGRect(x: snap(x), y: snap(age * (15 + rnd(i, 7) * 20) + 20 * age * age - 3), width: px * 2, height: px)),
                 with: .color(ink.opacity(0.35 + 0.5 * rnd(i, 8))))
    }

    let n = CGFloat(word.count)
    let unit = max(0.5, min(3, ((geo.slot - 8) / (6 * n - 1) * 2).rounded(.down) / 2))
    for (i, ch) in word.enumerated() {
        let x = cx + (CGFloat(i) - (n - 1) / 2) * 6 * unit + inkOffset(word) * unit
        blit(&ctx, glyph(ch), CGPoint(x: x, y: y + 3.5 * unit), ink, unit: unit)
    }
}

struct Overlay: View {
    @ObservedObject var model: Model
    let geo: Geometry
    var frozen: Date? = nil
    @Environment(\.colorScheme) var scheme
    var body: some View {
        TimelineView(.animation(paused: model.job == nil)) { tl in
            Canvas { ctx, _ in
                if let job = model.job { draw(&ctx, job: job, geo: geo, now: frozen ?? tl.date, dark: scheme == .dark) }
            }
        }
    }
}

// MARK: - Character select

// Text in the same pixel font as the menu bar.
struct PixelText: View {
    let text: String
    var unit: CGFloat = 4
    var tone = 1.0
    var body: some View {
        Canvas { ctx, _ in
            for (i, ch) in text.uppercased().enumerated() {
                blit(&ctx, glyph(ch), CGPoint(x: (CGFloat(i) * 6 + 2.5) * unit, y: 7 * unit), Color(white: tone), unit: unit)
            }
        }
        .frame(width: CGFloat(max(1, text.count * 6 - 1)) * unit, height: 7 * unit)
    }
}

// One headshot above a round stage; the chosen one bobs.
struct Stage: View {
    let who: Runner
    let running: Bool
    var body: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                Ellipse().fill(Color(white: 0.08)).frame(width: 96, height: 24).offset(y: 5)
                Ellipse().fill(Color(white: 0.2)).frame(width: 96, height: 24)
                Ellipse().stroke(Color(white: running ? 0.95 : 0.5), lineWidth: 2).frame(width: 80, height: 17)
            }
            .shadow(color: .white.opacity(running ? 0.45 : 0), radius: 7)
            TimelineView(.animation(paused: !running)) { tl in
                let beat = tl.date.timeIntervalSinceReferenceDate / stepTime
                Image(decorative: who.image, scale: 1).resizable().interpolation(.none)
                    .frame(width: 88, height: 88)          // 2x, so every pixel stays square
                    .offset(y: running ? -abs(sin(beat * .pi)) * 6 : 0)
            }
            .offset(y: -14)
        }
        .frame(width: 100, height: 112, alignment: .bottom)
    }
}

// Character select inside the menu: whoever is front and centre is the runner.
struct Chooser: View {
    @State var index: Int
    let pick: (String) -> Void

    func turn(_ by: Int) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            index = (index + by + runners.count) % runners.count
        }
        pick(runners[index].id)
    }
    func arrow(_ name: String, _ by: Int) -> some View {
        Button { turn(by) } label: {
            Image(systemName: name).font(.system(size: 14, weight: .heavy)).foregroundColor(.white)
                .frame(width: 26, height: 34)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.14)))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(0.5), lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    var body: some View {
        let n = runners.count
        VStack(spacing: 8) {
            PixelText(text: "SELECT CHARACTER", unit: 2)
            ZStack {
                ForEach(Array(runners.enumerated()), id: \.element.id) { i, r in
                    let d = (i - index + n + n / 2) % n - n / 2       // shortest way round
                    Stage(who: r, running: d == 0)
                        .scaleEffect(d == 0 ? 1 : 0.6, anchor: .bottom)
                        .opacity(d == 0 ? 1 : abs(d) == 1 ? 0.5 : 0)
                        .offset(x: CGFloat(d) * 86, y: d == 0 ? 0 : -14)
                        .zIndex(d == 0 ? 1 : 0)
                        .onTapGesture { turn(d) }
                        .allowsHitTesting(abs(d) == 1)
                }
                HStack {
                    arrow("chevron.left", -1)
                    Spacer()
                    arrow("chevron.right", 1)
                }
                .padding(.horizontal, 8)
                .zIndex(2)
            }
            .frame(width: 300, height: 116)
            PixelText(text: runners[index].name, unit: 2)
        }
        .padding(.vertical, 12)
        .frame(width: 300)
        .background(LinearGradient(colors: [Color(white: 0.16), Color(white: 0.36)], startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, 6)
    }
}

// The showcase mode switch in the menu.
struct ShowcaseSwitch: View {
    @AppStorage("showcase") var on = false
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "rectangle.on.rectangle").frame(width: 18)
            Text("Showcase mode")
            Spacer()
            Capsule().fill(on ? Color.green : Color.gray.opacity(0.55))      // drawn, so it keeps its colour in a menu
                .frame(width: 34, height: 19)
                .overlay(Circle().fill(Color.white).padding(2).shadow(radius: 1), alignment: on ? .trailing : .leading)
        }
        .font(.system(size: 13))
        .padding(.horizontal, 14)
        .frame(width: 312, height: 28)
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeOut(duration: 0.15)) { on.toggle() } }
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(on ? "on" : "off")
        .onChange(of: on) { now in
            // Asks once for Accessibility access, used only to see where the app menus end.
            if now { _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary) }
        }
    }
}

// MARK: - App

final class Panel: NSPanel {
    override func constrainFrameRect(_ r: NSRect, to screen: NSScreen?) -> NSRect { r }  // allow over menu bar
}

// True while anything (dictation, a call) is using the microphone. Needs no permission.
func micInUse() -> Bool {
    var address = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultInputDevice,
                                             mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
    var device = AudioDeviceID(0), running = UInt32(0), size = UInt32(MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &device) == noErr else { return false }
    address.mSelector = kAudioDevicePropertyDeviceIsRunningSomewhere
    size = UInt32(MemoryLayout<UInt32>.size)
    return AudioObjectGetPropertyData(device, &address, 0, nil, &size, &running) == noErr && running != 0
}

// Left edge of the first menu bar icon beside the camera, measured while the mic is off.
var quietEdge: CGFloat?

// Room between the camera and the icons, leaving space for the orange mic badge.
func freeSpace(_ screen: NSScreen, from notchRight: CGFloat) -> CGFloat {
    let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []
    let top = NSScreen.screens[0].frame.maxY - screen.frame.maxY   // CG coordinates start top-left
    var edge = screen.frame.width
    // Widths of invisible items some apps leave in the menu bar. Set per Mac:
    // defaults write local.hop ignoreWidths -array -int 41
    let ghosts = UserDefaults.standard.array(forKey: "ignoreWidths") as? [Int] ?? []
    for w in windows where w[kCGWindowLayer as String] as? Int == 25 {
        guard let d = w[kCGWindowBounds as String] as? NSDictionary,
              let r = CGRect(dictionaryRepresentation: d), abs(r.minY - top) < 2,
              !ghosts.contains(Int(r.width)) else { continue }
        let x = r.minX - screen.frame.minX
        if x >= notchRight - 1 { edge = min(edge, x) }
    }
    if micInUse() {
        edge = min(edge, (quietEdge ?? edge) - 48)      // 48 = width of the badge
    } else {
        quietEdge = edge
    }
    return max(40, edge - notchRight)     // the whole gap
}

// True while anything is sharing or recording the screen. Uses a private macOS call, looked up
// at run time so a future macOS without it just reports false. Needs no permission.
func screenIsShared() -> Bool {
    typealias Check = @convention(c) () -> Bool
    guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGSIsScreenWatcherPresent") else { return false }
    return unsafeBitCast(symbol, to: Check.self)()
}

// Where the front app's menus end, per app, from the last complete reading.
var knownMenuEnds: [pid_t: CGFloat] = [:]

// Needs Accessibility permission. A slow or half-answered read (common in busy browsers) reuses the
// app's last complete one; nil if there has never been one, which counts as no room on the left.
func menuEnd(_ screen: NSScreen, before notchLeft: CGFloat) -> CGFloat? {
    guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
    let pid = app.processIdentifier
    let element = AXUIElementCreateApplication(pid)
    AXUIElementSetMessagingTimeout(element, 0.1)
    func read(_ from: AXUIElement, _ name: String) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(from, name as CFString, &value) == .success ? value : nil
    }
    guard let bar = read(element, kAXMenuBarAttribute),
          let items = read(bar as! AXUIElement, kAXChildrenAttribute) as? [AXUIElement],
          !items.isEmpty else { return knownMenuEnds[pid] }
    var end: CGFloat = 0
    for item in items {
        guard let p = read(item, kAXPositionAttribute), let s = read(item, kAXSizeAttribute) else { return knownMenuEnds[pid] }
        var origin = CGPoint.zero, size = CGSize.zero
        AXValueGetValue(p as! AXValue, .cgPoint, &origin)
        AXValueGetValue(s as! AXValue, .cgSize, &size)
        let left = origin.x - screen.frame.minX
        // A menu wrapped past the camera means the left side is full.
        if size.width > 0 && left >= notchLeft { end = notchLeft }
        else if left >= 0 { end = max(end, left + size.width) }
    }
    knownMenuEnds[pid] = end
    return end
}

func layout(_ screen: NSScreen) -> (NSRect, Geometry) {
    let f = screen.frame
    var left = f.width / 2, right = f.width / 2
    if let l = screen.auxiliaryTopLeftArea, let r = screen.auxiliaryTopRightArea {
        left = l.width
        right = f.width - r.width
    }
    let bar = max(screen.safeAreaInsets.top, f.maxY - screen.visibleFrame.maxY, 24)
    let height: CGFloat = 80
    // Showcase (left of the camera) is used while sharing, or when forced from the menu, but only if
    // the front app's menus leave room. Otherwise go right, or, while sharing, shrink to the icon.
    let shared = screenIsShared()
    let rightGap = freeSpace(screen, from: right)
    let rightSlot = min(maxSlot, rightGap - 4)
    var slot = rightSlot, gap = rightGap, showcase = false, iconOnly = false
    if shared || UserDefaults.standard.bool(forKey: "showcase") {
        // Without the permission there is nothing to read, so assume a modest gap.
        let room = AXIsProcessTrusted() ? menuEnd(screen, before: left).map { left - $0 - 6 } ?? 0 : 120
        if room >= minLeftSlot {
            slot = min(maxSlot, room)
            gap = room + 6
            showcase = true
        } else if shared {
            iconOnly = true
        }
    }
    return (NSRect(x: f.minX, y: f.maxY - height, width: f.width, height: height),
            Geometry(width: f.width, notchLeft: left, notchRight: right, barHeight: bar,
                     slot: slot, spare: max(0, (gap - slot) / 2), iconOnly: iconOnly, showcase: showcase))
}

// The menu bar icon. `step` makes him run on the spot.
func menuIcon(_ step: Int? = nil) -> NSImage {
    let legs = (step ?? 0) % 2 == 0 ? legsA : legsB
    let lift: CGFloat = step.map { $0 % 2 == 0 ? 0 : 1.5 } ?? 0
    let head = NSImage(cgImage: runner.image, size: .zero)
    return NSImage(size: NSSize(width: 18, height: 20), flipped: true) { _ in
        let unit: CGFloat = step == nil ? 0.4 : 0.37        // a little headroom to hop
        let top = step == nil ? 0 : 1.5 - lift
        head.draw(in: NSRect(x: 0, y: top, width: 44 * unit, height: 44 * unit), from: .zero,
                  operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high.rawValue])
        for (y, row) in legs.enumerated() {
            for (x, tone) in row.enumerated() where tone > 0 {
                NSColor(white: shades[Int(tone)], alpha: 1).setFill()
                NSRect(x: CGFloat(x) * unit, y: top + CGFloat(44 + y) * unit, width: unit, height: unit).fill()
            }
        }
        return true
    }
}

final class Delegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let model = Model()
    var panel: Panel!
    var item: NSStatusItem!
    var timer: Timer?

    var watcher = Watcher()
    var watchTimer: Timer?
    var watched = 0

    // Animate whatever is building, testing or installing, however it was started.
    func watch() {
        let busy = model.job.map { !$0.kind.words && $0.end == nil } ?? false
        guard let change = watcher.tick(runningKinds(), busy: busy) else { return }
        if change.action == "start" { watched += 1 }
        let id = "proc-\(watched)"
        // If a wrapper or hook has taken over since, leave its job alone.
        if change.action == "done" && !(model.job?.id == id && model.job?.end == nil) { return }
        event(change.action, change.kind, id)
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        watchTimer = Timer.scheduledTimer(withTimeInterval: 0.7, repeats: true) { [weak self] _ in self?.watch() }
        panel = Panel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .statusBar
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        // Distance from the right edge; you can also Command-drag the icon, which is remembered.
        UserDefaults.standard.register(defaults: ["NSStatusItem Preferred Position hop": 415])
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "hop"
        item.button?.image = menuIcon()
        let menu = NSMenu()
        picker.isEnabled = true
        menu.addItem(picker)
        menu.addItem(.separator())
        let demos = NSMenu()
        for name in kinds.keys.sorted() {
            let m = NSMenuItem(title: "Demo: \(name)", action: #selector(demo(_:)), keyEquivalent: "")
            m.target = self
            m.representedObject = name
            demos.addItem(m)
        }
        let showDemos = NSMenuItem(title: "Show demo actions", action: nil, keyEquivalent: "")
        showDemos.submenu = demos
        menu.addItem(showDemos)
        menu.addItem(.separator())
        let show = NSMenuItem()
        show.view = NSHostingView(rootView: ShowcaseSwitch())
        show.view!.frame.size = show.view!.fittingSize
        menu.addItem(show)
        menu.addItem(NSMenuItem(title: "Quit Hop", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        menu.delegate = self
        item.menu = menu
        let trusted = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)   // to find where menus end
        UserDefaults.standard.set(trusted, forKey: "accessibility")

        DistributedNotificationCenter.default().addObserver(
            forName: channel, object: nil, queue: .main) { [weak self] n in
                let parts = (n.object as? String ?? "").split(separator: "|").map(String.init)
                if parts.count == 3 { self?.event(parts[0], parts[1], parts[2]) }
            }
    }

    let picker = NSMenuItem()

    // Built when the menu opens and dropped when it closes, so nothing animates unseen.
    func menuWillOpen(_ menu: NSMenu) {
        guard menu === item.menu else { return }
        let view = NSHostingView(rootView: Chooser(index: runners.firstIndex { $0.id == runner.id } ?? 0) { [weak self] id in
            runner = runners.first { $0.id == id }!
            UserDefaults.standard.set(id, forKey: "runner")
            self?.item.button?.image = menuIcon()
        })
        view.frame.size = view.fittingSize
        picker.view = view
    }

    func menuDidClose(_ menu: NSMenu) {
        if menu === item.menu { picker.view = NSView(frame: picker.view?.frame ?? .zero) }
    }

    @objc func demo(_ sender: NSMenuItem) {
        let name = sender.representedObject as! String
        let id = UUID().uuidString
        event("start", name, id)
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { self.event("done", name, id) }
    }

    var held: (geo: Geometry, checked: Date)?
    var leftFreeSince: Date?

    // Leaving the left side is immediate; going back waits until it has stayed free, so the
    // timeline sticks to the right instead of hopping between the two.
    func settle(_ new: Geometry) -> Geometry {
        let now = Date()
        guard new.showcase, let old = held, !old.geo.showcase, now.timeIntervalSince(old.checked) < 1 else {
            leftFreeSince = nil
            held = (new, now)
            return new
        }
        let since = leftFreeSince ?? now
        leftFreeSince = since
        let result = now.timeIntervalSince(since) >= 2 ? new : old.geo
        held = (result, now)
        return result
    }

    func event(_ action: String, _ kind: String, _ id: String) {
        // The built-in (notched) display if there is one, else the main one.
        guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
        let (frame, first) = layout(screen)
        let geo = settle(first)
        model.handle(action, kind, id)
        var shown = geo
        var step = 0
        func present(_ g: Geometry) {
            if g.iconOnly { panel.orderOut(nil); return }
            panel.contentView = NSHostingView(rootView: Overlay(model: model, geo: g))
            panel.appearance = item.button?.effectiveAppearance   // match the other icons
            panel.setFrame(frame, display: true)
            panel.orderFrontRegardless()
            item.button?.image = menuIcon()
        }
        present(geo)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] t in
            guard let self else { return }
            let now = self.settle(layout(screen).1)   // follow the front app, the mic badge and screen sharing
            if now.slot != shown.slot || now.start != shown.start || now.iconOnly != shown.iconOnly {
                shown = now
                present(now)
            }
            if shown.iconOnly {
                step += 1
                let busy = self.model.job.map { $0.end.map { Date() < $0 } ?? true } ?? false
                self.item.button?.image = menuIcon(busy ? step : nil)
            }
            guard self.model.expired(Date()) else { return }
            if self.model.job?.end != nil && self.model.resume() { return }
            self.model.working = []
            self.model.job = nil
            self.panel.orderOut(nil)
            self.item.button?.image = menuIcon()
            t.invalidate()
        }
    }
}

// MARK: - Entry point: no arguments = app, otherwise command line client

let args = Array(CommandLine.arguments.dropFirst())

if args.first == "sharing" {
    print(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "CGSIsScreenWatcherPresent") == nil ? "unavailable" : "\(screenIsShared())")
} else if args.first == "space", let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main {
    let g = layout(screen).1             // hop space: where the timeline would be now
    print(g.iconOnly ? "icon only" : "\(g.showcase ? "left" : "right") \(g.slot)")
} else if args.first == "snapshot", args.count == 4, let secs = Double(args[2]) {
    // hop snapshot <kind> <seconds> <file.png>: render one frame (finishes at 3s)
    MainActor.assumeIsolated {
        if let id = ProcessInfo.processInfo.environment["HOP_RUNNER"] { runner = runners.first { $0.id == id } ?? runner }
        let model = Model()
        let t0 = Date()
        model.handle("start", args[1], "s", now: t0)
        if secs >= 3 { model.handle("done", args[1], "s", now: t0.addingTimeInterval(3)) }
        let geo = Geometry(width: 1470, notchLeft: 646, notchRight: 825, barHeight: 32,
                           slot: Double(ProcessInfo.processInfo.environment["HOP_SLOT"] ?? "").map { CGFloat($0) } ?? 118)
        let view = ZStack(alignment: .topLeading) {
            Color(white: ProcessInfo.processInfo.environment["HOP_DARK"] == nil ? 0.94 : 0.13)
            Rectangle().fill(.black).frame(width: 179, height: 32).offset(x: 646)
            Overlay(model: model, geo: geo, frozen: t0.addingTimeInterval(secs))
        }.frame(width: 1470, height: 460)
            .environment(\.colorScheme, ProcessInfo.processInfo.environment["HOP_DARK"] == nil ? .light : .dark)
        let r = ImageRenderer(content: view)
        r.scale = 2
        let rep = NSBitmapImageRep(cgImage: r.cgImage!)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: args[3]))
    }
} else if args.first == "picker", args.count == 2 {
    MainActor.assumeIsolated {
        if let id = ProcessInfo.processInfo.environment["HOP_RUNNER"] { runner = runners.first { $0.id == id } ?? runner }
        let r = ImageRenderer(content: Chooser(index: runners.firstIndex { $0.id == runner.id } ?? 0) { _ in })
        r.scale = 2
        try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!
            .write(to: URL(fileURLWithPath: args[1]))
    }
} else if args.first == "classify" {
    print(classify(Array(args.dropFirst())) ?? "-")          // hop classify <command line>
} else if args.first == "detect" {
    print(runningKinds().sorted().joined(separator: " "))    // hop detect: what is running now
} else if let action = args.first {
    guard ["start", "done", "fail"].contains(action), args.count >= 2 else {
        print("usage: hop start|done|fail <\(kinds.keys.sorted().joined(separator: "|"))> [id]")
        exit(2)
    }
    if NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).isEmpty {
        // Launch the app that contains this binary, then give it a moment to listen.
        let app = URL(fileURLWithPath: Bundle.main.executablePath!).resolvingSymlinksInPath()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let open = Process()
        open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        open.arguments = ["-g", app.path]
        try? open.run()
        open.waitUntilExit()
        Thread.sleep(forTimeInterval: 0.8)
    }
    DistributedNotificationCenter.default().postNotificationName(
        channel, object: "\(action)|\(args[1])|\(args.count > 2 ? args[2] : "cli")",
        userInfo: nil, deliverImmediately: true)
} else {
    let app = NSApplication.shared
    let delegate = Delegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
