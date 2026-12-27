# LYRICA for iOS (Native SwiftUI)

Created by **Shivaansh Parikh** — native **iOS 17+** SwiftUI edition of LYRICA with:
- 10-second unskippable **"Made by Shivaansh Parikh"** launch screen
- 3-step Taste Quiz (Languages, Genres, Moods)
- **Live iTunes Search API** music playback + **LRCLIB** synced lyrics + **iPhone Files** (`.mp3`/`.m4a`/`.wav`) importer
- **All 12 Lyric Worlds**: Deep Void (3D black room + subtle rainbow + 10 huge chunks), Voxel Verse, Liquid Glass (naked sculpted glass letters + Hammer/Blowtorch Nirav), Paper Ink (giant-pencil Nirav), Cyber Terminal, Sunset Synth, Kinetic Poster, Aurora Sky, 3 Secret VIP Worlds (Crown Sanctum, Quantum Prism, Supernova), and **Doomsday** (Doctor Doom throwing green lyrics vs. Captain America w/ Mjolnir, Thor w/ Stormbreaker + solo Odinforce cutscene, Deadpool guns/katana, Wolverine red-hot claws cutscene, Cyclops visor-off, Mr. Fantastic rubber slingshot, visible damage/blood & finale KO!)
- **Buff Nirav** interactive mascot: Ask Nirav navigator, Quiz Songs, Wildcard Song, Hype & Flex, and **Red-Curtain Playlist Creator**
- **10 Selectable App Icons** (including Secret VIP **Lyrica Royal Crown**)
- **3-Tier Badges**: Owner (`LYRICA-OWNER-SHIVAANSH`), VIP (`LYRICA-VIP`), Tester (`LYRICA-TEST-01`..`03`)
- **Automatic Birthday Celebrations**: **March 10** (Shivaansh) & **December 28** (Nirav + flexing party-hat Nirav) with **60fps fireworks** and offline **Happy Birthday** music-box synth!

## Option 1 — Build `.ipa` in the Cloud for Free (No Mac Needed!)
1. Upload this entire folder (or just `Lyrica-iOS/`) to a **GitHub** repository (`main` branch).
2. Open the **Actions** tab → select **Build LYRICA iOS IPA** → click **Run workflow**.
3. Wait ~3–4 minutes for the `macos-15` runner to compile and package **`Lyrica-iOS.ipa`**.
4. Download **`Lyrica-iOS-ipa`** from the workflow run's **Artifacts** section and unzip it to get `Lyrica-iOS.ipa`.

## Sideload onto iPhone / iPad
- **AltStore / SideStore**: Open AltStore → My Apps → `+` → pick `Lyrica-iOS.ipa`.
- **Sideloadly** (Windows/Mac): Connect iPhone via USB → drag `Lyrica-iOS.ipa` → enter your Apple ID → Start → trust the certificate in *Settings → General → VPN & Device Management*.
- **TrollStore**: Share `Lyrica-iOS.ipa` directly to TrollStore to permanently install.

## Option 2 — Build Locally on a Mac (Xcode)
```bash
brew install xcodegen
cd Lyrica-iOS
xcodegen generate
open Lyrica.xcodeproj
```
Select your Team under **Signing & Capabilities** and run on your iPhone or Simulator.
