import SwiftUI

enum LyricaBirthdayPerson: String {
    case shivaansh
    case nirav

    var title: String {
        switch self {
        case .shivaansh: return "Happy Birthday, Shivaansh!"
        case .nirav: return "Happy Birthday, Nirav!"
        }
    }

    var subtitle: String {
        switch self {
        case .shivaansh: return "Founder & Creator of LYRICA"
        case .nirav: return "The Legend & Buff Mascot of LYRICA"
        }
    }

    var message: String {
        switch self {
        case .shivaansh:
            return "Wishing you an unforgettable birthday, Shivaansh Parikh! May your year be filled with legendary beats, infinite creativity, and unstoppable wins."
        case .nirav:
            return "Happy Birthday, Nirav! Wishing you massive gains, epic playlists, non-stop laughs, and an unstoppable year ahead. Cartoon Nirav is flexing extra hard today!"
        }
    }

    var badge: String {
        switch self {
        case .shivaansh: return "MARCH 10 · FOUNDER'S DAY"
        case .nirav: return "DECEMBER 28 · NIRAV'S DAY"
        }
    }

    var primaryColor: Color {
        switch self {
        case .shivaansh: return Color(hex: 0xFFD166)
        case .nirav: return Color(hex: 0x00F0FF)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .shivaansh: return Color(hex: 0xB9A7FF)
        case .nirav: return Color(hex: 0xFF7CE5)
        }
    }
}

func detectTodayLyricaBirthday() -> LyricaBirthdayPerson? {
    let comps = Calendar.current.dateComponents([.month, .day], from: Date())
    if comps.month == 3 && comps.day == 10 { return .shivaansh }
    if comps.month == 12 && comps.day == 28 { return .nirav }
    return nil
}

struct LyricaBirthdayOverlay: View {
    let person: LyricaBirthdayPerson
    let onDismiss: () -> Void

    @State private var synth = HappyBirthdaySynth()
    @State private var isMuted: Bool = false
    @State private var startDate: Date = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(startDate)
            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x04050D), Color(hex: 0x0B0A1A), Color(hex: 0x05040C)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                Canvas { context, size in
                    drawFireworks(context: &context, size: size, t: t)
                    drawConfetti(context: &context, size: size, t: t)
                }
                .ignoresSafeArea()

                VStack(spacing: 14) {
                    Canvas { context, size in
                        let cakeX = person == .nirav ? size.width * 0.42 : size.width * 0.50
                        drawCake(context: &context, base: CGPoint(x: cakeX, y: size.height * 0.85), t: t)
                        if person == .nirav {
                            drawPartyNirav(context: &context, feet: CGPoint(x: size.width * 0.72, y: size.height * 0.88), t: t)
                        }
                    }
                    .frame(height: 100)

                    Text(person.badge)
                        .font(.system(size: 10, weight: .black))
                        .tracking(1.2)
                        .foregroundColor(person.primaryColor)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(person.primaryColor.opacity(0.16))
                        .clipShape(Capsule())

                    Text(person.title)
                        .font(.system(size: 24, weight: .black))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text(person.subtitle)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(person.secondaryColor)
                    Text(person.message)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.86))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 10) {
                        Button {
                            isMuted.toggle()
                            if isMuted { synth.stop() } else { synth.start() }
                        } label: {
                            Text(isMuted ? "🔇 Unmute" : "🎵 Mute")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(person.primaryColor)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(person.primaryColor.opacity(0.5), lineWidth: 1))
                        }
                        Button {
                            isMuted = false
                            synth.start()
                        } label: {
                            Text("↻ Replay Song")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.35), lineWidth: 1))
                        }
                    }

                    Button {
                        synth.stop()
                        onDismiss()
                    } label: {
                        Text("Celebrate! 🎉")
                            .font(.system(size: 15, weight: .extrabold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(person.primaryColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(24)
                .background(Color(hex: 0x0C0B18).opacity(0.88))
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(LinearGradient(colors: [person.primaryColor, person.secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.6)
                )
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .padding(.horizontal, 24)
            }
        }
        .onAppear {
            startDate = Date()
            synth.start()
        }
        .onDisappear {
            synth.stop()
        }
    }

    private func drawFireworks(context: inout GraphicsContext, size: CGSize, t: Double) {
        let shells: [(CGFloat, CGFloat, CGFloat, Double, Double, Color, Color)] = [
            (0.18, 0.20, 0.22, 2.9, 0.0, Color(hex: 0xFFD166), Color(hex: 0xFF5E7E)),
            (0.82, 0.78, 0.20, 3.2, 0.6, Color(hex: 0x00F0FF), Color(hex: 0xB9A7FF)),
            (0.50, 0.52, 0.16, 3.5, 1.2, Color(hex: 0xFF7CE5), Color(hex: 0xFFF0A8)),
            (0.26, 0.30, 0.34, 3.1, 1.8, Color(hex: 0x00FF88), Color(hex: 0x38BDF8)),
            (0.72, 0.68, 0.32, 2.8, 2.3, Color(hex: 0xFF8C42), Color(hex: 0xFFD166)),
            (0.12, 0.16, 0.44, 3.4, 2.9, Color(hex: 0xB9A7FF), Color.white)
        ]
        for sh in shells {
            let cyc = ((t + sh.4).truncatingRemainder(dividingBy: sh.3)) / sh.3
            let peak = CGPoint(x: sh.1 * size.width, y: sh.2 * size.height)
            if cyc < 0.28 {
                let asc = CGFloat(cyc / 0.28)
                let ease = 1.0 - (1.0 - asc) * (1.0 - asc)
                let rx = sh.0 * size.width + (peak.x - sh.0 * size.width) * ease
                let ry = size.height * 0.96 + (peak.y - size.height * 0.96) * ease
                var line = Path()
                line.move(to: CGPoint(x: rx, y: ry + 26))
                line.addLine(to: CGPoint(x: rx, y: ry))
                context.stroke(line, with: .color(Color(hex: 0xFFE599).opacity(0.75)), lineWidth: 2.2)
            } else {
                let b = CGFloat((cyc - 0.28) / 0.72)
                let fade = Double(max(0, 1.0 - b * b))
                let maxR = min(size.width, size.height) * 0.24
                let dist = maxR * (1.0 - (1.0 - b) * (1.0 - b))
                let grav = b * b * 44
                for i in 0..<22 {
                    let ang = CGFloat(i) / 22.0 * CGFloat.pi * 2.0
                    let head = CGPoint(x: peak.x + cos(ang) * dist, y: peak.y + sin(ang) * dist + grav)
                    let tail = CGPoint(x: peak.x + cos(ang) * max(0, dist - 16), y: peak.y + sin(ang) * max(0, dist - 16) + grav * 0.78)
                    var seg = Path()
                    seg.move(to: tail)
                    seg.addLine(to: head)
                    let col = (i % 2 == 0) ? sh.5 : sh.6
                    context.stroke(seg, with: .color(col.opacity(fade * 0.9)), lineWidth: 2.0)
                    context.fill(Path(ellipseIn: CGRect(x: head.x - 1.8, y: head.y - 1.8, width: 3.6, height: 3.6)), with: .color(.white.opacity(fade)))
                }
            }
        }
    }

    private func drawConfetti(context: inout GraphicsContext, size: CGSize, t: Double) {
        let colors: [Color] = [Color(hex: 0xFFD166), Color(hex: 0xFF7CE5), Color(hex: 0x00F0FF), Color(hex: 0xB9A7FF), Color(hex: 0x00FF88)]
        for i in 0..<32 {
            let phase = Double(i) * 0.73
            let speed = 0.08 + Double(i % 5) * 0.02
            let frac = (t * speed + phase).truncatingRemainder(dividingBy: 1.0)
            let x = CGFloat((Double(i) * 0.031 + sin(t * 2.0 + phase) * 0.025).truncatingRemainder(dividingBy: 1.0)) * size.width
            let y = CGFloat(-18.0 + frac * Double(size.height + 36))
            context.fill(Path(CGRect(x: x, y: y, width: 6, height: 10)), with: .color(colors[i % colors.count].opacity(0.8)))
        }
    }

    private func drawCake(context: inout GraphicsContext, base: CGPoint, t: Double) {
        context.fill(Path(roundedRect: CGRect(x: base.x - 32, y: base.y - 24, width: 64, height: 22), cornerRadius: 5), with: .color(person.secondaryColor))
        context.fill(Path(roundedRect: CGRect(x: base.x - 24, y: base.y - 42, width: 48, height: 20), cornerRadius: 5), with: .color(Color(hex: 0xFFF3E0)))
        for s in -2...2 {
            context.fill(Path(ellipseIn: CGRect(x: base.x + CGFloat(s * 9) - 5, y: base.y - 46, width: 10, height: 10)), with: .color(person.primaryColor))
        }
        for c in -1...1 {
            let cx = base.x + CGFloat(c * 13)
            let topY = base.y - 60
            context.fill(Path(roundedRect: CGRect(x: cx - 2.4, y: topY, width: 4.8, height: 16), cornerRadius: 1.5), with: .color(c == 0 ? person.primaryColor : person.secondaryColor))
            let fl = CGFloat(sin(t * 14.0 + Double(c) * 2.1) * 1.4)
            context.fill(Path(ellipseIn: CGRect(x: cx - 2.8 + fl * 0.3, y: topY - 11, width: 5.6, height: 9.5)), with: .color(Color(hex: 0xFFD166)))
        }
    }

    private func drawPartyNirav(context: inout GraphicsContext, feet: CGPoint, t: Double) {
        let bounce = CGFloat(abs(sin(t * 4.5)) * 3.0)
        let hip = CGPoint(x: feet.x, y: feet.y - 12 - bounce)
        let shoulder = CGPoint(x: hip.x, y: hip.y - 12)
        let head = CGPoint(x: shoulder.x, y: shoulder.y - 7)
        var legs = Path()
        legs.move(to: hip); legs.addLine(to: CGPoint(x: feet.x - 5, y: feet.y))
        legs.move(to: hip); legs.addLine(to: CGPoint(x: feet.x + 5, y: feet.y))
        context.stroke(legs, with: .color(.white), lineWidth: 2)
        var torso = Path()
        torso.move(to: CGPoint(x: shoulder.x - 6.5, y: shoulder.y))
        torso.addLine(to: CGPoint(x: shoulder.x + 6.5, y: shoulder.y))
        torso.addLine(to: CGPoint(x: hip.x + 2.8, y: hip.y))
        torso.addLine(to: CGPoint(x: hip.x - 2.8, y: hip.y))
        torso.closeSubpath()
        context.fill(torso, with: .color(Color(hex: 0x14182C)))
        context.stroke(torso, with: .color(.white), lineWidth: 1.5)
        var arms = Path()
        arms.move(to: CGPoint(x: shoulder.x - 6.5, y: shoulder.y + 1)); arms.addLine(to: CGPoint(x: shoulder.x - 12, y: shoulder.y - 5)); arms.addLine(to: CGPoint(x: shoulder.x - 9, y: shoulder.y - 11))
        arms.move(to: CGPoint(x: shoulder.x + 6.5, y: shoulder.y + 1)); arms.addLine(to: CGPoint(x: shoulder.x + 12, y: shoulder.y - 5)); arms.addLine(to: CGPoint(x: shoulder.x + 9, y: shoulder.y - 11))
        context.stroke(arms, with: .color(.white), lineWidth: 2)
        let headRect = CGRect(x: head.x - 5.5, y: head.y - 5.5, width: 11, height: 11)
        context.fill(Path(ellipseIn: headRect), with: .color(Color(hex: 0x14182C)))
        context.stroke(Path(ellipseIn: headRect), with: .color(.white), lineWidth: 1.6)
        var hat = Path()
        hat.move(to: CGPoint(x: head.x - 4.8, y: head.y - 4.8))
        hat.addLine(to: CGPoint(x: head.x, y: head.y - 16))
        hat.addLine(to: CGPoint(x: head.x + 4.8, y: head.y - 4.8))
        hat.closeSubpath()
        context.fill(hat, with: .color(Color(hex: 0xFF7CE5)))
        context.fill(Path(ellipseIn: CGRect(x: head.x - 2, y: head.y - 18, width: 4, height: 4)), with: .color(Color(hex: 0xFFD166)))
    }
}
