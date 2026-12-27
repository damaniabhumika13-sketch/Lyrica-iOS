import SwiftUI

struct LyricaSettingsView: View {
    @EnvironmentObject private var access: LyricaAccessManager
    @Binding var openIconsTrigger: Bool
    @Binding var openAccessTrigger: Bool
    let onRetakeQuiz: () -> Void

    @State private var codeInput: String = ""
    @State private var feedbackMessage: String?
    @State private var showIconsSheet: Bool = false
    @State private var showAccessSheet: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                sectionCard(title: "Theme") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(LyricaTheme.allCases) { theme in
                                Button {
                                    access.setTheme(theme)
                                } label: {
                                    VStack(spacing: 6) {
                                        Circle().fill(theme.accent).frame(width: 24, height: 24)
                                        Text(theme.rawValue)
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(access.activeTheme == theme ? theme.accent : .white.opacity(0.7))
                                    }
                                    .padding(10)
                                    .background(Color.white.opacity(access.activeTheme == theme ? 0.12 : 0.04))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }

                sectionCard(title: "Customization") {
                    Button { showIconsSheet = true } label: {
                        settingsRow(icon: "app.badge.fill", title: "App Icons", subtitle: "10 custom LYRICA icons incl. Secret VIP Crown")
                    }
                    Button { showAccessSheet = true } label: {
                        settingsRow(icon: "checkmark.seal.fill", title: "Tester & VIP Access", subtitle: access.tier == .none ? "Enter invite code to unlock VIP Worlds & Crown" : access.tier.badgeTitle)
                    }
                    Button { onRetakeQuiz() } label: {
                        settingsRow(icon: "sparkles", title: "Retake Taste Quiz", subtitle: "Update languages, genres & mood picks")
                    }
                }

                sectionCard(title: "About LYRICA") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("LYRICA for iOS")
                            .font(.system(size: 16, weight: .black))
                            .foregroundColor(access.activeTheme.accent)
                        Text("Made by Shivaansh Parikh")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text("Native SwiftUI edition · 12 Kinetic Lyric Worlds · Buff Nirav Mascot · Annual Birthdays: March 10 & December 28")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.68))
                    }
                }
            }
            .padding(16)
        }
        .onChange(of: openIconsTrigger) { _, newValue in
            if newValue {
                showIconsSheet = true
                openIconsTrigger = false
            }
        }
        .onChange(of: openAccessTrigger) { _, newValue in
            if newValue {
                showAccessSheet = true
                openAccessTrigger = false
            }
        }
        .sheet(isPresented: $showIconsSheet) {
            appIconsSheet
        }
        .sheet(isPresented: $showAccessSheet) {
            accessCodeSheet
        }
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .black))
                .tracking(1.2)
                .foregroundColor(access.activeTheme.accent)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(access.activeTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private func settingsRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(access.activeTheme.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 12)).foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.white.opacity(0.35))
        }
        .padding(.vertical, 6)
    }

    private var appIconsSheet: some View {
        NavigationStack {
            List(LyricaAppIconOption.all) { option in
                let locked = option.requiresVIP && !access.hasSecretVipAccess
                Button {
                    if locked {
                        feedbackMessage = "Secret VIP Crown requires a Tester, VIP, or Owner badge."
                        showIconsSheet = false
                        showAccessSheet = true
                    } else {
                        access.applyAppIcon(option) { err in
                            feedbackMessage = err ?? "App icon updated to \(option.name)!"
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(option.previewColor)
                            .frame(width: 36, height: 36)
                        VStack(alignment: .leading) {
                            Text(option.name)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                            if option.requiresVIP {
                                Text(locked ? "LOCKED · Requires Badge" : "SECRET VIP ICON")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(Color(hex: 0xFFD166))
                            }
                        }
                        Spacer()
                        if access.selectedIconId == option.id {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(access.activeTheme.accent)
                        } else if locked {
                            Image(systemName: "lock.fill").foregroundColor(Color(hex: 0xFFD166))
                        }
                    }
                }
                .listRowBackground(access.activeTheme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(access.activeTheme.background)
            .navigationTitle("App Icons")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showIconsSheet = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var accessCodeSheet: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Current Tier: \(access.tier.badgeTitle)")
                    .font(.system(size: 15, weight: .extrabold))
                    .foregroundColor(access.tier.badgeColor)
                TextField("Enter access code...", text: $codeInput)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .padding(14)
                    .background(access.activeTheme.surface)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                Button {
                    let result = access.redeemCode(codeInput)
                    feedbackMessage = result.1
                    if result.0 { codeInput = "" }
                } label: {
                    Text("Redeem Code")
                        .font(.system(size: 15, weight: .extrabold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(access.activeTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                if access.tier != .none {
                    Button("Revoke Badge", role: .destructive) {
                        access.revokeBadge()
                        feedbackMessage = "Badge removed."
                    }
                }
                if let msg = feedbackMessage {
                    Text(msg)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                }
                Spacer()
            }
            .padding(20)
            .background(access.activeTheme.background.ignoresSafeArea())
            .navigationTitle("Tester & VIP Access")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { showAccessSheet = false }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
