// Draws the project animations for the profile. Run: swiftc art/main.swift -o /tmp/art && /tmp/art assets
import AppKit
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

func ease(_ t: Double, _ from: Double, _ length: Double) -> Double {
    let x = min(max((t - from) / length, 0), 1)
    return x * x * (3 - 2 * x)
}
/// Like ease, but overshoots a little before settling.
func pop(_ t: Double, _ from: Double, _ length: Double) -> Double {
    let x = min(max((t - from) / length, 0), 1) - 1
    return x <= -1 ? 0 : 1 + 2.4 * x * x * x + 1.4 * x * x
}
func rgb(_ hex: Int) -> Color {
    Color(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
}
func rounded(_ size: Double, _ weight: Font.Weight = .black) -> Font { .system(size: size, weight: weight, design: .rounded) }

// MARK: Tiny Words

struct Page: Shape {
    var side: Double
    func path(in r: CGRect) -> Path {
        var p = Path()
        let x = { (v: Double) in side > 0 ? r.minX + v * r.width : r.maxX - v * r.width }
        p.move(to: CGPoint(x: x(0), y: r.minY + 14))
        p.addQuadCurve(to: CGPoint(x: x(1), y: r.minY + 6), control: CGPoint(x: x(0.5), y: r.minY - 12))
        p.addLine(to: CGPoint(x: x(1), y: r.maxY - 8))
        p.addQuadCurve(to: CGPoint(x: x(0), y: r.maxY), control: CGPoint(x: x(0.5), y: r.maxY - 26))
        p.closeSubpath()
        return p
    }
}
struct Leaf: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY), control: CGPoint(x: r.minX, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY))
        return p
    }
}
struct TinyWords: View {
    let t: Double
    var body: some View {
        let right = t >= 3, talking = (t > 0.6 && t < 1.9) || (t > 3 && t < 4)
        let grow = pop(t, 3.1, 0.8), hop = right ? abs(sin((t - 3) * 7)) * 12 * (1 - ease(t, 3.6, 0.8)) : 0
        ZStack {
            rgb(0xFFF1DF)
            Ellipse().fill(rgb(0xFFDDB8)).frame(width: 760, height: 130).offset(y: 165)
            // Sprout
            ZStack {
                Capsule().fill(rgb(0x5E9C3F)).frame(width: 7, height: 62).offset(y: 6)
                Leaf().fill(rgb(0x7DBB4F)).frame(width: 46, height: 30).offset(x: 24, y: 6)
                Leaf().fill(rgb(0x6AAA45)).frame(width: 40, height: 26).scaleEffect(x: -1).offset(x: -21, y: 18)
                Circle().fill(rgb(0xF9B233)).frame(width: 40).offset(y: -36)
                Circle().fill(rgb(0xC2410C)).frame(width: 17).offset(y: -36)
            }
            .scaleEffect(grow, anchor: .bottom).offset(x: 205, y: 82)
            // Book
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(rgb(0xEA580C)).frame(width: 226, height: 132).offset(y: 10)
                HStack(spacing: 0) {
                    Page(side: -1).fill(.white).frame(width: 103, height: 128)
                    Page(side: 1).fill(rgb(0xFFF8EF)).frame(width: 103, height: 128)
                }
                ForEach([-1.0, 1], id: \.self) { side in
                    Circle().fill(rgb(0x33201A)).frame(width: 17, height: t.truncatingRemainder(dividingBy: 2.7) < 0.12 ? 3 : 17).offset(x: side * 40, y: -12)
                    Ellipse().fill(rgb(0xFDBA9B)).frame(width: 24, height: 13).offset(x: side * 64, y: 12)
                }
                Ellipse().fill(rgb(0xC2410C)).frame(width: talking ? 24 : 30, height: talking ? 10 + 14 * abs(sin(t * 11)) : 7).offset(y: 20)
            }
            .rotationEffect(.degrees(right ? 0 : sin(t * 3) * 3)).offset(x: -10, y: 80 - hop)
            Group {
                if right {
                    Text("Photosynthesis!").font(rounded(56)).foregroundStyle(rgb(0xC2410C)).scaleEffect(0.6 + 0.4 * pop(t, 3, 0.45))
                } else if t > 0.6 {
                    Text(String("Foe-toe-sinfy-sis?".prefix(Int((t - 0.6) * 15)))).font(rounded(42, .bold)).foregroundStyle(rgb(0x8A5A3C)).rotationEffect(.degrees(-3))
                }
            }
            .offset(y: -100)
        }
    }
}

// MARK: susscore

struct Suss: View {
    let t: Double
    var body: some View {
        let link = "y0u-w0n-a-b0at.example", typed = String(link.prefix(Int(max(0, t - 0.3) * 18)))
        let scan = ease(t, 1.8, 1.7), found = ease(t, 3.4, 0.7), shake = t > 3.9 && t < 4.4 ? sin(t * 60) * 5 : 0
        let hot = rgb(0xFF4D4D)
        ZStack {
            rgb(0x0F1210)
            // Meter
            ZStack {
                ForEach(0..<15, id: \.self) { i in
                    let place = Double(i) / 14
                    Capsule().fill([rgb(0x7BD88F), rgb(0xFFC83D), hot][min(i / 5, 2)].opacity(found * 1.15 >= place && t > 3.4 ? 1 : 0.18))
                        .frame(width: 13, height: 34).offset(y: -112).rotationEffect(.degrees(-84 + 168 * place))
                }
                Capsule().fill(.white).frame(width: 7, height: 78).offset(y: -39).rotationEffect(.degrees(-84 + 162 * found + shake))
                Circle().fill(.white).frame(width: 24)
            }
            .offset(y: -28)
            // Link
            Text(typed + (t < 1.8 && Int(t * 4) % 2 == 0 ? "|" : " ")).font(.system(size: 27, weight: .semibold, design: .monospaced))
                .foregroundStyle(t > 3.4 ? hot : .white)
                .frame(width: 440, height: 62).background(rgb(0x1D231F), in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(t > 3.4 ? hot : rgb(0x39443C), lineWidth: 3)).offset(x: shake, y: 42)
            // Magnifier with a suspicious eye
            ZStack {
                Capsule().fill(rgb(0xFFC83D)).frame(width: 15, height: 58).offset(y: 58).rotationEffect(.degrees(-42))
                Circle().fill(.white).frame(width: 76)
                Circle().fill(rgb(0x0F1210)).frame(width: 28).offset(x: sin(t * 9) * 9, y: 7)
                Rectangle().fill(rgb(0xFFC83D)).frame(width: 80, height: 34).offset(y: -26).clipShape(Circle().size(width: 76, height: 76).offset(x: 2, y: -21))
                Circle().strokeBorder(rgb(0xFFC83D), lineWidth: 10).frame(width: 88)
            }
            .offset(x: -190 + 380 * scan, y: 44).opacity(t > 1.7 && t < 3.7 ? 1 : 0)
            Text("Super sus.").font(rounded(48)).foregroundStyle(hot).scaleEffect(pop(t, 3.9, 0.4)).offset(y: 122)
        }
    }
}

// MARK: Kaapworks

struct Kaap: View {
    let t: Double
    private let rows = [["Next.js", "", "PostgreSQL"], ["TypeScript", "React", "Node.js", "GraphQL"], ["Swift", "Redis", "AI agents", "Product"]]
    var body: some View {
        let land = min(max((t - 3) / 0.42, 0), 1), drop = 1 - land * land, thud = t > 3.42 ? exp(-(t - 3.42) * 7) * sin((t - 3.42) * 42) * 7 : 0
        ZStack(alignment: .topLeading) {
            rgb(0x47130B)
            Rectangle().fill(rgb(0x210C08)).frame(width: 640, height: 66).offset(y: 284)
            ForEach(0..<3, id: \.self) { row in
                ForEach(0..<rows[row].count, id: \.self) { column in
                    let wide = row == 0, start = 0.15 + Double(2 - row) * 0.6 + Double(column) * 0.12
                    let fall = min(max((t - start) / 0.38, 0), 1), me = rows[row][column].isEmpty
                    // The top row has the gap, so the last block can drop straight in.
                    let width = wide ? (column == 1 ? 232.0 : 150) : 133, x = wide ? [48.0, 204, 442][column] : 48 + Double(column) * 139
                    block(me ? "Me" : rows[row][column], width: width, me: me)
                        .offset(x: x, y: 104 + Double(row) * 60 - (me ? drop : 1 - fall * fall) * 380 + (me ? max(0, thud * 0.3) : thud * (row == 0 ? -1 : 0.2)))
                }
            }
            Text(t < 3 ? "Something’s missing." : "There we go.").font(rounded(38)).foregroundStyle(rgb(0xFFE1D9))
                .frame(width: 640).offset(y: 34).opacity(t < 3 ? ease(t, 2, 0.3) : ease(t, 3.5, 0.25))
        }
    }
    private func block(_ text: String, width: Double, me: Bool) -> some View {
        HStack(spacing: 14) {
            if me { eye; Text(text); eye } else { Text(text) }
        }
        .font(rounded(me ? 30 : 20, me ? .black : .bold)).foregroundStyle(rgb(0x210C08))
        .frame(width: width, height: 54).background(me ? rgb(0xFF7A60) : rgb(0xFFE1D9), in: RoundedRectangle(cornerRadius: 7))
    }
    private var eye: some View {
        Circle().fill(.white).frame(width: 24).overlay(Circle().fill(rgb(0x210C08)).frame(width: 11).offset(y: t < 3.5 ? 4 : 0))
    }
}

// MARK: Charlize

struct Charlize: View {
    let t: Double
    private let wall = rgb(0x1238A8), ink = rgb(0x0C1C4A), due = rgb(0xFFC928)
    private let jobs = [("Fern", "thirsty"), ("Bins", "tonight"), ("Gran", "call her")]
    var body: some View {
        let up = pop(t, 2.2, 0.6), look = t < 3 ? 0.0 : t < 4.4 ? -1 + min(2, floor((t - 3) / 0.45)) : 0
        ZStack {
            wall
            ForEach(0..<3, id: \.self) { i in
                let start = 0.2 + Double(i) * 0.3, age = t - start, done = t > 3.25 + Double(i) * 0.45
                // Hangs from its screw and swings to rest.
                sign(jobs[i].0, jobs[i].1, done: done)
                    .scaleEffect(pop(t, start, 0.35))
                    .rotationEffect(.degrees(age > 0 ? exp(-age * 2.2) * sin(age * 9) * 14 : 0), anchor: .top)
                    .offset(x: Double(i - 1) * 190, y: -72)
            }
            // Charlize
            ZStack {
                plate(width: 236, height: 150)
                ForEach([-1.0, 1], id: \.self) { side in
                    Capsule().fill(ink).frame(width: 20, height: t.truncatingRemainder(dividingBy: 2.6) < 0.12 ? 4 : 26)
                        .offset(x: side * 34 + look * 12, y: t > 3 && t < 4.6 ? -36 : -30)
                }
                Circle().trim(from: 0.08, to: 0.42).stroke(ink, style: StrokeStyle(lineWidth: 6, lineCap: .round)).frame(width: 44).offset(x: look * 8, y: t > 4.6 ? -22 : -26)
                    .scaleEffect(x: t > 4.6 ? 1.25 : 1)
                Text(t > 4.6 ? "All done." : "Charlize").font(rounded(26)).foregroundStyle(ink).offset(y: 34)
            }
            .offset(y: 290 - 190 * up)
        }
    }
    private func plate(width: Double, height: Double) -> some View {
        RoundedRectangle(cornerRadius: 18).fill(.white).frame(width: width, height: height)
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(ink, lineWidth: 3).padding(7))
    }
    private func sign(_ name: String, _ note: String, done: Bool) -> some View {
        ZStack {
            plate(width: 172, height: 124)
            Circle().fill(ink).frame(width: 7).offset(y: -44)
            Text(name).font(rounded(29)).foregroundStyle(ink).offset(y: -15)
            Text(done ? "done" : note).font(rounded(19, .bold)).foregroundStyle(done ? .white : ink)
                .padding(.horizontal, 10).frame(height: 30).background(done ? wall : due, in: RoundedRectangle(cornerRadius: 6)).offset(y: 25)
        }
    }
}

// MARK: Output

@MainActor func save<V: View>(_ name: String, _ scene: (Double) -> V) {
    let rate = 14.0, count = Int(6 * rate), url = URL(fileURLWithPath: CommandLine.arguments[1]).appendingPathComponent(name + ".gif")
    let file = CGImageDestinationCreateWithURL(url as CFURL, UTType.gif.identifier as CFString, count, nil)!
    CGImageDestinationSetProperties(file, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
    for i in 0..<count {
        let image = ImageRenderer(content: scene(Double(i) / rate).frame(width: 640, height: 350).clipped()).cgImage!
        CGImageDestinationAddImage(file, image, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 1 / rate]] as CFDictionary)
    }
    precondition(CGImageDestinationFinalize(file))
}
MainActor.assumeIsolated {
    save("tiny-words") { TinyWords(t: $0) }
    save("susscore") { Suss(t: $0) }
    save("kaapworks") { Kaap(t: $0) }
    save("charlize") { Charlize(t: $0) }
}
