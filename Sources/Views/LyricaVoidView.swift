import SwiftUI

struct LyricaVoidView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @EnvironmentObject private var audio: LyricaAudioEngine
    let onExitVoid: () -> Void

    @State private var showStyleSheet: Bool = false
    @State private var showFXSheet: Bool = false
    @State private var startDate: Date = Date()

    var body: some View {
        let worldId = access.effectiveWorldId
        let preset = LyricaWorldPreset.all.first(where: { $0.id == worldId }) ?? LyricaWorldPreset.all[0]

        ZStack {
            if worldId == 11 {
                LyricaDoomsdayView()
            } else {
                TimelineView(.animation) { timeline in
                    let t = timeline.date.timeIntervalSince(startDate)
                    let lineIdx = audio.activeLineIndex
                    let activeText = audio.lyrics.indices.contains(lineIdx) ? audio.lyrics[lineIdx].text : (audio.currentTrack?.title ?? "LYRICA")
                    let drop = CGFloat(audio.dropProgress)
                    let pulse = CGFloat(audio.bassPulse)

                    ZStack {
                        Canvas { context, size in
                            drawWorldBackdrop(context: &context, size: size, worldId: worldId, t: t, drop: drop, pulse: pulse, accent: access.activeTheme.accent)
                        }
                        .ignoresSafeArea()

                        lyricForeground(worldId: worldId, text: activeText, lineIdx: lineIdx, t: t, drop: drop, pulse: pulse)
                            .padding(.horizontal, 24)
                    }
                }
            }

            // Top exit button
            VStack {
                HStack {
                    Button {
                        onExitVoid()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.down")
                            Text("Exit Void")
                        }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.black.opacity(0.65))
                        .clipShape(Capsule())
                    }
                    Spacer()
                    Button {
                        audio.togglePlayPause()
                    } label: {
                        Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                            .foregroundColor(.white)
                            .padding(9)
                            .background(Color.black.opacity(0.65))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                Spacer()

                // Bottom-left STYLE & FX pills
                HStack(spacing: 8) {
                    Button { showStyleSheet = true } label: {
                        Text("STYLE · \(preset.name.uppercased())")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(preset.swatch)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.78))
                            .overlay(Capsule().stroke(preset.swatch.opacity(0.65), lineWidth: 1))
                            .clipShape(Capsule())
                    }
                    Button { showFXSheet = true } label: {
                        Text("FX")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(preset.swatch)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.78))
                            .overlay(Capsule().stroke(preset.swatch.opacity(0.65), lineWidth: 1))
                            .clipShape(Capsule())
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 22)
            }
        }
        .onAppear { startDate = Date() }
        .sheet(isPresented: $showStyleSheet) { stylePickerSheet }
        .sheet(isPresented: $showFXSheet) { fxSheet }
    }

    @ViewBuilder
    private func lyricForeground(worldId: Int, text: String, lineIdx: Int, t: Double, drop: CGFloat, pulse: CGFloat) -> some View {
        switch worldId {
        case 0: // Deep Void — mounted on Floor/Ceiling/Walls/Middle; crisp black on subtle rainbow drop
            let surf = access.centerOnlyLyrics ? 0 : (lineIdx % 5)
            let isDrop = drop > 0.30
            let rx: Double = isDrop ? 0 : (surf == 3 ? 28 : (surf == 4 ? -28 : 0))
            let ry: Double = isDrop ? 0 : (surf == 1 ? 26 : (surf == 2 ? -26 : 0))
            Text(text)
                .font(.system(size: 28, weight: .black))
                .foregroundColor(isDrop ? Color(hex: 0x07070C) : access.activeTheme.accent)
                .multilineTextAlignment(.center)
                .shadow(color: isDrop ? .white.opacity(0.45) : access.activeTheme.accent.opacity(0.75), radius: 14)
                .rotation3DEffect(.degrees(rx), axis: (x: 1, y: 0, z: 0))
                .rotation3DEffect(.degrees(ry), axis: (x: 0, y: 1, z: 0))
                .scaleEffect(1.0 + pulse * 0.06)
        case 2: // Liquid Glass — pure naked sculpted glass letters (zero box/pill outlines!)
            Text(text)
                .font(.system(size: 29, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: drop > 0.2
                            ? [.white, Color(hue: (t * 0.35).truncatingRemainder(dividingBy: 1.0), saturation: 0.55, brightness: 1.0), .white]
                            : [.white.opacity(0.92), Color(hex: 0x9BE8FF).opacity(0.60), .white.opacity(0.96), Color(hex: 0xFFE0FA).opacity(0.82)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(hex: 0x38BDF8).opacity(0.75), radius: 14)
                .multilineTextAlignment(.center)
                .offset(y: CGFloat(sin(t * 2.2) * 8.0))
                .scaleEffect(1.0 + pulse * 0.05)
        case 3: // Paper Ink
            Text(text)
                .font(.system(size: 26, weight: .bold, design: .serif))
                .foregroundColor(drop > 0.3 ? Color(hex: 0xFFE28A) : Color(hex: 0x1E1A16))
                .multilineTextAlignment(.center)
        case 6: // Kinetic Poster
            Text(text.uppercased())
                .font(.system(size: 30, weight: .black))
                .foregroundColor(drop > 0.25 ? Color(hex: 0xFF0055) : .black)
                .multilineTextAlignment(.center)
                .rotationEffect(.degrees(sin(t * 1.4) * 3.0))
        default:
            Text(text)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, LyricaWorldPreset.all.first(where: { $0.id == worldId })?.swatch ?? .white],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: (LyricaWorldPreset.all.first(where: { $0.id == worldId })?.swatch ?? .white).opacity(0.75), radius: 16)
                .multilineTextAlignment(.center)
                .scaleEffect(1.0 + pulse * 0.06)
        }
    }

    private func drawWorldBackdrop(context: inout GraphicsContext, size: CGSize, worldId: Int, t: Double, drop: CGFloat, pulse: CGFloat, accent: Color) {
        let w = size.width
        let h = size.height
        let speed: Double = access.warpSpeedMode == 0 ? 0.55 : (access.warpSpeedMode == 2 ? 1.65 : 1.0)
        let depth = t * speed

        switch worldId {
        case 0: // Deep Void: 3D Obsidian Room + Subtle Pastel Rainbow + 10 Huge Chunks
            if drop > 0.05 {
                let colors: [Color] = [Color(hex: 0xE5C4D2), Color(hex: 0xECD6C0), Color(hex: 0xE2E6C5), Color(hex: 0xC5E3E2), Color(hex: 0xC4D6EC), Color(hex: 0xD5C6E8), Color(hex: 0xE5C4D2)]
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .conicGradient(Gradient(colors: colors), center: CGPoint(x: w * 0.5, y: h * 0.48), angle: .degrees(t * 38.0)))
            } else {
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))
                let vp = CGPoint(x: w * 0.5, y: h * 0.48)
                let endW = w * 0.30
                let endH = h * 0.26
                let far = CGRect(x: vp.x - endW * 0.5, y: vp.y - endH * 0.5, width: endW, height: endH)
                context.stroke(Path(far), with: .color(accent.opacity(0.35)), lineWidth: 1.8)
                var corners = Path()
                corners.move(to: .zero); corners.addLine(to: CGPoint(x: far.minX, y: far.minY))
                corners.move(to: CGPoint(x: w, y: 0)); corners.addLine(to: CGPoint(x: far.maxX, y: far.minY))
                corners.move(to: CGPoint(x: w, y: h)); corners.addLine(to: CGPoint(x: far.maxX, y: far.maxY))
                corners.move(to: CGPoint(x: 0, y: h)); corners.addLine(to: CGPoint(x: far.minX, y: far.maxY))
                context.stroke(corners, with: .color(accent.opacity(0.24)), lineWidth: 1.4)
                for i in 0..<8 {
                    let frac = CGFloat(((depth * 0.42 + Double(i) / 8.0).truncatingRemainder(dividingBy: 1.0)))
                    let rx = far.minX * (1.0 - frac)
                    let ry = far.minY * (1.0 - frac)
                    let rw = endW + (w - endW) * frac
                    let rh = endH + (h - endH) * frac
                    context.stroke(Path(CGRect(x: rx, y: ry, width: rw, height: rh)), with: .color(accent.opacity(Double(frac * 0.30))), lineWidth: 1.0 + frac * 1.8)
                }
            }
            if drop > 0.02 {
                // 10 huge obsidian room slabs separating outward & snapping back
                let cx = w * 0.5
                let cy = h * 0.48
                let slabCount = 10
                for s in 0..<slabCount {
                    let ang = CGFloat(s) / CGFloat(slabCount) * CGFloat.pi * 2.0
                    let dist = drop * max(w, h) * 0.72
                    let tx = cx + cos(ang) * dist
                    let ty = cy + sin(ang) * dist
                    let r = CGRect(x: tx - w * 0.24, y: ty - h * 0.20, width: w * 0.48, height: h * 0.40)
                    context.fill(Path(r), with: .color(Color(hex: 0x05060C).opacity(Double(max(0, 1.0 - drop * 0.85)))))
                    context.stroke(Path(r), with: .color(Color.white.opacity(Double(0.55 * (1.0 - drop * 0.6)))), lineWidth: 2.0)
                }
            }
        case 2: // Liquid Glass — Volumetric underwater shafts & 3D bubbles
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [Color(hex: 0x020F1F), Color(hex: 0x062742), Color(hex: 0x031426)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            for b in 0..<6 {
                let topX = w * (0.08 + CGFloat(b) * 0.17) + CGFloat(sin(depth * 0.6 + Double(b)) * 22.0)
                var beam = Path()
                beam.move(to: CGPoint(x: topX - 18, y: 0))
                beam.addLine(to: CGPoint(x: topX + 18, y: 0))
                beam.addLine(to: CGPoint(x: topX + 75, y: h * 0.88))
                beam.addLine(to: CGPoint(x: topX - 75, y: h * 0.88))
                beam.closeSubpath()
                let col = drop > 0.2 ? Color(hue: (t * 0.3 + Double(b) * 0.14).truncatingRemainder(dividingBy: 1.0), saturation: 0.5, brightness: 1.0) : Color(hex: 0xC2F5FF)
                context.fill(beam, with: .color(col.opacity(0.11)))
            }
            for i in 0..<24 {
                let bt = CGFloat((depth * (0.07 + Double(i % 5) * 0.025) + Double(i) * 0.37).truncatingRemainder(dividingBy: 1.0))
                let bx = w * CGFloat((Double(i) * 0.043).truncatingRemainder(dividingBy: 1.0)) + CGFloat(sin(depth + Double(i)) * 10.0)
                let by = h * (1.04 - bt * 1.04)
                let br: CGFloat = 5 + CGFloat(i % 4) * 3.5
                context.stroke(Path(ellipseIn: CGRect(x: bx - br, y: by - br, width: br * 2, height: br * 2)), with: .color(Color(hex: 0xC2F5FF).opacity(0.45)), lineWidth: 1.2)
            }
        case 3: // Paper Ink — Lined notebook + giant-pencil Nirav writing!
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(drop > 0.3 ? Color(hex: 0x140F0B) : Color(hex: 0xF6F1E6)))
            var y: CGFloat = 52
            while y < h {
                var ln = Path(); ln.move(to: CGPoint(x: 0, y: y)); ln.addLine(to: CGPoint(x: w, y: y))
                context.stroke(ln, with: .color(drop > 0.3 ? Color(hex: 0xFFE28A).opacity(0.10) : Color(hex: 0x8C7A64).opacity(0.22)), lineWidth: 1)
                y += 34
            }
            let penX = w * CGFloat(0.20 + 0.60 * ((sin(depth * 1.8) * 0.5) + 0.5))
            var pencil = Path()
            pencil.move(to: CGPoint(x: penX, y: h * 0.62))
            pencil.addLine(to: CGPoint(x: penX + 26, y: h * 0.52))
            context.stroke(pencil, with: .color(Color(hex: 0xF5C542)), lineWidth: 7)
        case 6: // Kinetic Poster
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(drop > 0.25 ? Color(hex: 0x111111) : Color(hex: 0xFFD166)))
        default: // Voxel / Cyber / Sunset / Aurora / VIP Worlds
            let swatch = LyricaWorldPreset.all.first(where: { $0.id == worldId })?.swatch ?? accent
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [Color(hex: 0x05040E), swatch.opacity(0.28 + Double(drop) * 0.3), Color(hex: 0x04030A)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            for i in 0..<18 {
                let ang = CGFloat(depth * 0.8 + Double(i) * 0.35)
                let rad = min(w, h) * CGFloat(0.12 + Double(i % 5) * 0.08) * (1.0 + pulse * 0.14)
                let px = w * 0.5 + cos(ang) * rad
                let py = h * 0.5 + sin(ang) * rad * 0.72
                let sz: CGFloat = 10 + CGFloat(i % 4) * 5
                context.stroke(Path(CGRect(x: px - sz * 0.5, y: py - sz * 0.5, width: sz, height: sz)), with: .color(swatch.opacity(0.55)), lineWidth: 1.5)
            }
        }
    }

    private var stylePickerSheet: some View {
        NavigationStack {
            List(LyricaWorldPreset.all) { preset in
                let locked = preset.requiresBadge && !access.hasSecretVipAccess
                Button {
                    if !locked {
                        access.setWorld(preset.id)
                        showStyleSheet = false
                    }
                } label: {
                    HStack(spacing: 12) {
                        Circle().fill(preset.swatch.opacity(locked ? 0.35 : 1.0)).frame(width: 22, height: 22)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(preset.name).font(.system(size: 15, weight: .bold)).foregroundColor(locked ? preset.swatch.opacity(0.7) : .white)
                            Text(preset.tagline).font(.system(size: 11)).foregroundColor(.white.opacity(0.62)).lineLimit(2)
                        }
                        Spacer()
                        if locked {
                            Text("LOCKED").font(.system(size: 9, weight: .black)).foregroundColor(Color(hex: 0xFFD166))
                        } else if access.effectiveWorldId == preset.id {
                            Text("ON").font(.system(size: 10, weight: .black)).foregroundColor(preset.swatch)
                        }
                    }
                }
                .listRowBackground(Color(hex: 0x12101C))
            }
            .scrollContentBackground(.hidden)
            .background(Color(hex: 0x0A0812))
            .navigationTitle("Lyric Worlds (12)")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Close") { showStyleSheet = false } }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var fxSheet: some View {
        NavigationStack {
            Form {
                Toggle("Center Lyrics Only", isOn: Binding(get: { access.centerOnlyLyrics }, set: { access.setCenterOnly($0) }))
                Picker("Warp Speed", selection: Binding(get: { access.warpSpeedMode }, set: { access.setWarpSpeed($0) })) {
                    Text("Calm").tag(0)
                    Text("Normal").tag(1)
                    Text("Hyper").tag(2)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(hex: 0x0A0812))
            .navigationTitle("Lyric FX")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { showFXSheet = false } }
            }
        }
        .preferredColorScheme(.dark)
    }
}
