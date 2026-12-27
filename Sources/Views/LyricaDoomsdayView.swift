import SwiftUI

private enum IOSDoomHero: Int, CaseIterable {
    case captainAmerica, thor, deadpool, wolverine, cyclops, mrFantastic

    var name: String {
        switch self {
        case .captainAmerica: return "CAPTAIN AMERICA"
        case .thor: return "THOR"
        case .deadpool: return "DEADPOOL"
        case .wolverine: return "WOLVERINE"
        case .cyclops: return "CYCLOPS"
        case .mrFantastic: return "MR. FANTASTIC"
        }
    }
}

struct LyricaDoomsdayView: View {
    @EnvironmentObject private var audio: LyricaAudioEngine
    @State private var fallenHero: IOSDoomHero = [.captainAmerica, .deadpool, .wolverine, .mrFantastic].randomElement() ?? .deadpool
    @State private var startDate: Date = Date()

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(startDate)
            let songP = min(max(audio.currentTime / max(audio.duration, 1), 0), 1)
            let isClawCut = songP >= 0.46 && songP < 0.57
            let armSevered = songP >= 0.54
            let hasFallen = songP >= 0.57
            let isThorOdinCut = songP >= 0.67 && songP < 0.79
            let hasOdin = songP >= 0.76
            let isFinale = songP >= 0.79
            let doomHp = max(0, 1.0 - max(0, (songP - 0.79) / 0.21) * 1.06)
            let isKO = isFinale && songP >= 0.96
            let lineIdx = audio.activeLineIndex
            let lineText = audio.lyrics.indices.contains(lineIdx) ? audio.lyrics[lineIdx].text : "DOOMSDAY"
            let lineP = CGFloat((audio.currentTime.truncatingRemainder(dividingBy: 3.2)) / 3.2)

            ZStack {
                Canvas { context, size in
                    drawDoomsdayScene(
                        context: &context,
                        size: size,
                        t: t,
                        songP: songP,
                        lineIdx: lineIdx,
                        lineP: lineP,
                        isClawCut: isClawCut,
                        armSevered: armSevered,
                        hasFallen: hasFallen,
                        isThorOdinCut: isThorOdinCut,
                        hasOdin: hasOdin,
                        isFinale: isFinale,
                        isKO: isKO
                    )
                }
                .ignoresSafeArea()

                VStack {
                    Spacer().frame(height: 54)
                    Text(hudTitle(isKO: isKO, isThorOdin: isThorOdinCut, isClaw: isClawCut, hasFallen: hasFallen && songP < 0.67, isFinale: isFinale, move: lineIdx % 5))
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundColor(isThorOdinCut || isKO ? Color(hex: 0xFFF0A8) : (isClawCut ? Color(hex: 0xFF1E38) : Color(hex: 0x00FF6A)))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color(hex: 0x04140B).opacity(0.86))
                        .clipShape(Capsule())

                    if isFinale {
                        HStack(spacing: 8) {
                            Text("DOOM").font(.system(size: 9, weight: .black, design: .monospaced)).foregroundColor(Color(hex: 0x00FF6A))
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.black.opacity(0.7))
                                    Capsule().fill(LinearGradient(colors: [Color(hex: 0x00FF6A), Color(hex: 0xFF3333)], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: g.size.width * CGFloat(doomHp))
                                }
                            }
                            .frame(width: 140, height: 7)
                            Text(isKO ? "KO" : "\(Int(doomHp * 100))%").font(.system(size: 9, weight: .black, design: .monospaced)).foregroundColor(.white)
                        }
                    }

                    Spacer()
                }

                // Thrown green mystic lyrics aimed straight at the heroes (moved up during cutscenes/finale)
                GeometryReader { geo in
                    let isSlingshot = !isClawCut && !isThorOdinCut && !isFinale && (lineIdx % 5 == 0)
                    let baseOffsetX: CGFloat = {
                        if isClawCut || isThorOdinCut || isFinale { return 0 }
                        if isSlingshot {
                            if lineP < 0.22 { return geo.size.width * (0.34 - (lineP / 0.22) * 0.44) }
                            if lineP < 0.50 { return -geo.size.width * 0.10 }
                            if lineP < 0.72 { return -geo.size.width * (0.10 + ((lineP - 0.50) / 0.22) * 0.14) }
                            let sn = (lineP - 0.72) / 0.28
                            return geo.size.width * (-0.24 + sn * sn * 0.58)
                        }
                        return geo.size.width * (0.30 - lineP * 0.46)
                    }()
                    let baseY: CGFloat = (isClawCut || isThorOdinCut) ? geo.size.height * 0.22 : (isFinale ? geo.size.height * 0.30 : geo.size.height * 0.72)

                    Text(lineText)
                        .font(.system(size: 24, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: (isKO || isThorOdinCut) ? [Color(hex: 0xFFFBE6), Color(hex: 0xFFD166)] : (isClawCut ? [Color(hex: 0xFFE4E6), Color(hex: 0xFF1E38)] : [.white, Color(hex: 0x00FF6A), Color(hex: 0x00B84D)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: isClawCut ? Color(hex: 0xFF1E38) : Color(hex: 0x00FF6A), radius: 10)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .position(x: geo.size.width * 0.5 + baseOffsetX, y: baseY)
                }
            }
        }
        .onAppear {
            startDate = Date()
            fallenHero = [.captainAmerica, .deadpool, .wolverine, .mrFantastic].randomElement() ?? .deadpool
        }
    }

    private func hudTitle(isKO: Bool, isThorOdin: Bool, isClaw: Bool, hasFallen: Bool, isFinale: Bool, move: Int) -> String {
        if isKO { return "🏆 DR. DOOM DEFEATED!" }
        if isThorOdin { return "⚡ LAST RESORT · THOR RECEIVES THE ODINFORCE!" }
        if isClaw { return "🔴 RED-HOT CLAWS · DOOM'S ARM SEVERED!" }
        if hasFallen { return "💀 \(fallenHero.name) HAS FALLEN!" }
        if isFinale { return "⚡ ODINFORCE FINALE · 5 SURVIVORS!" }
        switch move {
        case 0: return "MR. FANTASTIC · RUBBER SLINGSHOT!"
        case 1: return "DEADPOOL · DUAL GUNS & KATANA!"
        case 2: return "WOLVERINE & CAP · SHATTER!"
        case 3: return "CYCLOPS & THOR · COUNTER BLAST!"
        default: return "⚔️ SCATTERED BRAWL vs. DOOM!"
        }
    }

    private func drawDoomsdayScene(
        context: inout GraphicsContext,
        size: CGSize,
        t: Double,
        songP: Double,
        lineIdx: Int,
        lineP: CGFloat,
        isClawCut: Bool,
        armSevered: Bool,
        hasFallen: Bool,
        isThorOdinCut: Bool,
        hasOdin: Bool,
        isFinale: Bool,
        isKO: Bool
    ) {
        let w = size.width
        let h = size.height
        let groundY = h * 0.80
        let barH = h * 0.10

        if isThorOdinCut {
            // SOLO THOR ODINFORCE CUTSCENE (ONLY Thor on screen!)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [Color(hex: 0x05060E), Color(hex: 0x3B2804), Color(hex: 0x07060B)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            let beamW = CGFloat(60 + sin(t * 6.0) * 14)
            context.fill(Path(CGRect(x: w * 0.5 - beamW * 0.5, y: 0, width: beamW, height: groundY)), with: .color(Color(hex: 0xFFF0A8).opacity(0.42)))
            drawHero(context: &context, hero: .thor, pos: CGPoint(x: w * 0.5, y: groundY), scale: 1.55, t: t, odin: true, redHot: false)
            context.fill(Path(CGRect(x: 0, y: 0, width: w, height: barH)), with: .color(.black))
            context.fill(Path(CGRect(x: 0, y: h - barH, width: w, height: barH)), with: .color(.black))
            return
        }

        if isClawCut {
            // CUTSCENE #1: Cyclops supercharges Wolverine's claws red-hot -> stabs Doom!
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [Color(hex: 0x1C0408), Color(hex: 0x0A0205)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            drawHero(context: &context, hero: .cyclops, pos: CGPoint(x: w * 0.22, y: groundY), scale: 1.18, t: t, odin: false, redHot: false)
            drawHero(context: &context, hero: .wolverine, pos: CGPoint(x: w * 0.62, y: groundY), scale: 1.22, t: t, odin: false, redHot: true)
            drawDoom(context: &context, pos: CGPoint(x: w * 0.78, y: groundY), scale: 1.20, t: t, armSevered: true, isKO: false)
            var laser = Path()
            laser.move(to: CGPoint(x: w * 0.24, y: groundY - 34))
            laser.addLine(to: CGPoint(x: w * 0.64, y: groundY - 18))
            context.stroke(laser, with: .color(Color(hex: 0xFF1E38)), lineWidth: 8)
            context.fill(Path(CGRect(x: 0, y: 0, width: w, height: barH)), with: .color(.black))
            context.fill(Path(CGRect(x: 0, y: h - barH, width: w, height: barH)), with: .color(.black))
            return
        }

        // Latverian Night Sky + Emerald Eclipse + Ground
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [Color(hex: 0x030A07), hasOdin ? Color(hex: 0x241B08) : Color(hex: 0x082014), Color(hex: 0x040A08)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
        let moonR = min(w, h) * 0.16
        let moonC = CGPoint(x: w * 0.74, y: h * 0.23)
        context.fill(Path(ellipseIn: CGRect(x: moonC.x - moonR, y: moonC.y - moonR, width: moonR * 2, height: moonR * 2)), with: .color((hasOdin ? Color(hex: 0xFFD166) : Color(hex: 0x00FF6A)).opacity(0.8)))
        context.fill(Path(CGRect(x: 0, y: groundY, width: w, height: h - groundY)), with: .color(Color(hex: 0x081610)))
        var gLine = Path(); gLine.move(to: CGPoint(x: 0, y: groundY)); gLine.addLine(to: CGPoint(x: w, y: groundY))
        context.stroke(gLine, with: .color(Color(hex: 0x00FF6A).opacity(0.65)), lineWidth: 2.5)

        // Doctor Doom
        let doomX = isFinale ? w * 0.68 : w * 0.86
        drawDoom(context: &context, pos: CGPoint(x: doomX, y: groundY), scale: 1.12, t: t, armSevered: armSevered, isKO: isKO)

        // Scattered 6 heroes
        let lanes: [(IOSDoomHero, CGFloat)] = [
            (.mrFantastic, 0.48),
            (.wolverine, 0.36),
            (.captainAmerica, 0.26),
            (.deadpool, 0.18),
            (.thor, 0.11),
            (.cyclops, 0.05)
        ]
        for (hero, frac) in lanes {
            let hx = isFinale && !isKO ? doomX - (0.08 + frac * 0.42) * w : w * frac
            let isDown = hasFallen && hero == fallenHero
            if isDown {
                context.fill(Path(ellipseIn: CGRect(x: hx - 14, y: groundY - 4, width: 28, height: 9)), with: .color(Color(hex: 0xDC143C).opacity(0.85)))
                context.fill(Path(CGRect(x: hx - 12, y: groundY - 9, width: 24, height: 8)), with: .color(Color(hex: 0x475569)))
            } else {
                drawHero(context: &context, hero: hero, pos: CGPoint(x: hx, y: groundY), scale: 1.0, t: t, odin: hasOdin && hero == .thor, redHot: armSevered && hero == .wolverine)
                // Reed rubber slingshot stretching directly to the thrown lyric
                if hero == .mrFantastic && !isFinale && (lineIdx % 5 == 0) {
                    var sling = Path()
                    sling.move(to: CGPoint(x: hx, y: groundY - 22))
                    sling.addLine(to: CGPoint(x: w * (0.28 + lineP * 0.36), y: groundY - 24))
                    context.stroke(sling, with: .color(Color(hex: 0x7DD3FC)), lineWidth: 3.5)
                }
            }
        }
    }

    private func drawDoom(context: inout GraphicsContext, pos: CGPoint, scale: CGFloat, t: Double, armSevered: Bool, isKO: Bool) {
        if isKO {
            context.fill(Path(ellipseIn: CGRect(x: pos.x - 22 * scale, y: pos.y - 6 * scale, width: 44 * scale, height: 10 * scale)), with: .color(Color(hex: 0xDC143C).opacity(0.85)))
            context.fill(Path(CGRect(x: pos.x - 16 * scale, y: pos.y - 12 * scale, width: 32 * scale, height: 10 * scale)), with: .color(Color(hex: 0x0C5A2C)))
            return
        }
        let bob = CGFloat(sin(t * 2.2) * 3.0) * scale
        context.fill(Path(CGRect(x: pos.x - 10 * scale, y: pos.y - 30 * scale + bob, width: 20 * scale, height: 22 * scale)), with: .color(Color(hex: 0x94A3B8)))
        context.fill(Path(CGRect(x: pos.x - 4 * scale, y: pos.y - 30 * scale + bob, width: 8 * scale, height: 22 * scale)), with: .color(Color(hex: 0x0F7A3B)))
        context.fill(Path(ellipseIn: CGRect(x: pos.x - 7 * scale, y: pos.y - 42 * scale + bob, width: 14 * scale, height: 14 * scale)), with: .color(Color(hex: 0x0F7A3B)))
        context.fill(Path(CGRect(x: pos.x - 4 * scale, y: pos.y - 38 * scale + bob, width: 8 * scale, height: 7 * scale)), with: .color(Color(hex: 0xCBD5E1)))
        if armSevered {
            context.fill(Path(ellipseIn: CGRect(x: pos.x - 14 * scale, y: pos.y - 24 * scale + bob, width: 7 * scale, height: 7 * scale)), with: .color(Color(hex: 0xDC143C)))
            context.fill(Path(ellipseIn: CGRect(x: pos.x - 32 * scale, y: pos.y - 3 * scale, width: 18 * scale, height: 6 * scale)), with: .color(Color(hex: 0xDC143C).opacity(0.82)))
            context.fill(Path(CGRect(x: pos.x - 28 * scale, y: pos.y - 6 * scale, width: 12 * scale, height: 4 * scale)), with: .color(Color(hex: 0x94A3B8)))
        }
    }

    private func drawHero(context: inout GraphicsContext, hero: IOSDoomHero, pos: CGPoint, scale: CGFloat, t: Double, odin: Bool, redHot: Bool) {
        let bob = CGFloat(sin(t * 2.8 + Double(hero.rawValue)) * 2.0) * scale
        let bodyColor: Color = {
            switch hero {
            case .captainAmerica: return Color(hex: 0x1D4ED8)
            case .thor: return odin ? Color(hex: 0xFFD166) : Color(hex: 0x334155)
            case .deadpool: return Color(hex: 0xDC2626)
            case .wolverine: return Color(hex: 0xFACC15)
            case .cyclops: return Color(hex: 0x1E3A8A)
            case .mrFantastic: return Color(hex: 0x0284C7)
            }
        }()
        if odin {
            context.fill(Path(ellipseIn: CGRect(x: pos.x - 24 * scale, y: pos.y - 44 * scale, width: 48 * scale, height: 48 * scale)), with: .color(Color(hex: 0xFFF0A8).opacity(0.28)))
        }
        context.fill(Path(CGRect(x: pos.x - 7 * scale, y: pos.y - 26 * scale + bob, width: 14 * scale, height: 18 * scale)), with: .color(bodyColor))
        context.fill(Path(ellipseIn: CGRect(x: pos.x - 5.5 * scale, y: pos.y - 36 * scale + bob, width: 11 * scale, height: 11 * scale)), with: .color(bodyColor))
        if hero == .captainAmerica {
            context.fill(Path(ellipseIn: CGRect(x: pos.x + 2 * scale, y: pos.y - 24 * scale + bob, width: 13 * scale, height: 13 * scale)), with: .color(Color(hex: 0xDC2626)))
            context.fill(Path(ellipseIn: CGRect(x: pos.x + 5 * scale, y: pos.y - 21 * scale + bob, width: 7 * scale, height: 7 * scale)), with: .color(.white))
        } else if hero == .wolverine {
            var claws = Path()
            claws.move(to: CGPoint(x: pos.x + 7 * scale, y: pos.y - 20 * scale + bob))
            claws.addLine(to: CGPoint(x: pos.x + 17 * scale, y: pos.y - 24 * scale + bob))
            context.stroke(claws, with: .color(redHot ? Color(hex: 0xFF1E38) : Color(hex: 0xE2E8F0)), lineWidth: redHot ? 3.2 : 1.6)
        } else if hero == .cyclops {
            context.fill(Path(CGRect(x: pos.x - 1 * scale, y: pos.y - 32 * scale + bob, width: 6 * scale, height: 3 * scale)), with: .color(Color(hex: 0xFF1E38)))
        }
    }
}
