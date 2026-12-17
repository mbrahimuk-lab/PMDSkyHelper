import SwiftUI

struct PMDHelpGuideView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var router = PMDRouter.shared
    @State private var expandedSection: String? = "live-link"

    private struct HelpTopic: Identifiable {
        let id: String
        let title: String
        let subtitle: String
        let icon: String
        let accent: Color
        let bullets: [(heading: String, detail: String)]
        let actionLabel: String?
        let actionTab: MainTab?
    }

    private var topics: [HelpTopic] {
        [
            HelpTopic(
                id: "live-link",
                title: "Live Link & 3DS Wi-Fi Setup",
                subtitle: "Stream live dungeon HUD, map, party, and combat log from your 3DS",
                icon: "wifi",
                accent: .cyan,
                bullets: [
                    ("1. Set your iPhone IP on 3DS SD", "Put your iPhone's local IPv4 address (shown at the top of the Live Link tab, e.g. 192.168.1.68) on line 1 of sd:/3ds/PMD-Sky-Sync/phone_ip.txt."),
                    ("2. Install the custom nds-bootstrap", "Place nds-bootstrap-release.nds in sd:/_nds/nds-bootstrap-release.nds (always keep your original nds-bootstrap-release.nds.bak untouched)."),
                    ("3. Start Live Link on iPhone", "Open the Live Link tab and tap Listen. Allow Local Network access if iOS prompts you, and keep the app open while playing."),
                    ("4. In-Game 3DS Menu Controls", "Inside a dungeon, press L + Down + SELECT to open the nds-bootstrap menu: X toggles the top banner between Stats and Wi-Fi status (W:LIVE #0042), Y toggles Wi-Fi ON/OFF, and SELECT forces a reconnect.")
                ],
                actionLabel: "Open Live Link",
                actionTab: .liveLink
            ),
            HelpTopic(
                id: "xray-map",
                title: "X-Ray Specs, Landscape Map & Wiki Log",
                subtitle: "How to read map sparkles, full-screen landscape view, and clickable logs",
                icon: "eye.fill",
                accent: Color(red: 1.0, green: 0.84, blue: 0.36),
                bullets: [
                    ("X-Ray Specs Toggle", "Tap the X-Ray button on the minimap to switch between authentic explored DS view and full-floor X-Ray radar (revealing hidden enemies, items, unvisited stairs, Kecleon Shops, Monster Houses, and Secret Stairs)."),
                    ("Sparkling Rare Loot & Secret Stairs", "Rare items (Reviver/Joy/Golden Seeds, Gummis, TMs, Keys, Treasure Boxes, Shop items) blink with a golden/emerald star. Secret Bazaars and Secret Rooms sparkle with a violet-gold star!"),
                    ("Full-Screen Landscape Map", "Tap anywhere on the minimap (or the expand button) to open the full-bleed landscape map — it rotates sideways automatically even if Portrait Lock is on, supports pinch-to-zoom, and lists rare loot & wild foes as clickable Wiki pills."),
                    ("Clickable Combat Log", "Pokémon, items (including your imported Sky-Items-C2SP.json sprites), dungeons, and bosses inside the live Message Log are underlined — tap any name to open its Sky Wiki article right over Live Link.")
                ],
                actionLabel: "Try Live Link Preview",
                actionTab: .liveLink
            ),
            HelpTopic(
                id: "wireless-sync",
                title: "Wireless 3DS Sync, Missions & Revives",
                subtitle: "Wi-Fi save backups today + status of zero-password wireless missions",
                icon: "arrow.triangle.2.circlepath.circle.fill",
                accent: .green,
                bullets: [
                    ("What Works Wirelessly Today", "In Mail & 3DS → Wireless 3DS Sync, tap Start Server (TCP port 49521), then open sky-sync-3ds.3dsx on your 3DS to pull your 128 KiB .sav to iPhone or restore it back with automatic timestamped SD backups and dual checksum verification."),
                    ("Wonder Mail S Missions", "Use Mail & 3DS → Wonder Mail S to generate custom EU/US/JP 34-character mission codes (or one-tap presets like Golden Seeds, Secret Slab, and Seven Treasures), then enter them at the game's Wonder Mail S menu."),
                    ("SOS / A-OK Password Rescues", "Use Mail & 3DS → SOS / A-OK Rescue with the high-contrast keypad or camera scanner to convert any SOS Mail into an instant A-OK Mail revive code. Note: Explorers of Sky password rescues cannot attach helper items."),
                    ("Direct Wireless Mission / Revive Injection", "Writing jobs or A-OK revives straight into the .sav (zero typing) is intentionally held back until the exact packed bit offsets for the 8-slot Job List & Quicksave block are verified against a real .sav diff — protecting your save file from corruption.")
                ],
                actionLabel: "Open Mail & 3DS",
                actionTab: .mail
            ),
            HelpTopic(
                id: "items-and-twpatch",
                title: "Offline Item Sprites & Sharp 3DS Scaling",
                subtitle: "Importing Sky-Items-C2SP.json and making DS pixels crisp on 3DS",
                icon: "sparkles.rectangle.stack.fill",
                accent: .purple,
                bullets: [
                    ("Importing Official 16×16 Item Sprites", "Copy Sky-Items-C2SP.json to your iPhone Files app, open Sky Wiki → Items & Sprites, and tap Import Sky items from Files. Once imported, all 1,000+ sprites and stats work 100% offline in both Sky Wiki and Live Link X-Ray!"),
                    ("Sharper DS Graphics on 3DS (TWPatch)", "Install TWPatch via Universal-Updater, enable 'Enable loading external FIRMs and modules' in Luma3DS (hold SELECT on boot), choose 'Sono's crisp (tweaked)' in TWPatch, and hold START to patch TwlBg.cxi. Hold START/SELECT when launching the game for exact 1:1 native DS pixels.")
                ],
                actionLabel: "Open Sky Wiki",
                actionTab: .wiki
            ),
            HelpTopic(
                id: "troubleshooting",
                title: "Troubleshooting FAQ",
                subtitle: "Quick fixes for connection issues, IP changes, and backups",
                icon: "wrench.and.screwdriver.fill",
                accent: .orange,
                bullets: [
                    ("3DS shows W:NO PHONE IP", "Check that sd:/3ds/PMD-Sky-Sync/phone_ip.txt exists, has your iPhone's current Wi-Fi IPv4 on the first line, and both devices are on the same router/LAN."),
                    ("iPhone stays on 'Waiting for data'", "Confirm iPhone Settings → PMD Sky Helper → Local Network is ON, verify your router didn't assign your iPhone a new IP, and make sure you are inside an active dungeon floor (not Treasure Town)."),
                    ("Need to revert nds-bootstrap?", "Your original stock file is preserved at sd:/_nds/nds-bootstrap-release.nds.bak — rename or copy it back anytime to revert cleanly."),
                    ("Switching between PC test & 3DS", "Tap Stop then Listen again in Live Link whenever switching UDP senders so iOS binds cleanly to the new peer.")
                ],
                actionLabel: nil,
                actionTab: nil
            )
        ]
    }

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // Welcome Handbook Banner
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(t.gold.opacity(0.2))
                                .frame(width: 44, height: 44)
                            Image(systemName: "book.circle.fill")
                                .font(.title2)
                                .foregroundColor(t.gold)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Explorer’s Handbook")
                                .font(.title3.bold())
                                .foregroundColor(t.gold)
                            Text("Setup guides, Live Link controls, Wireless Sync & FAQ")
                                .font(.caption)
                                .foregroundColor(t.secondaryText)
                        }
                    }

                    // Quick 3-pill feature overview
                    HStack(spacing: 8) {
                        quickBadge(icon: "wifi", label: "Live Link\nUDP 49520", color: .cyan, t: t)
                        quickBadge(icon: "arrow.triangle.2.circlepath", label: "3DS Sync\nTCP 49521", color: .green, t: t)
                        quickBadge(icon: "book.closed.fill", label: "Offline\nSky Wiki", color: t.gold, t: t)
                    }
                }
                .pmdCard()

                // Expandable Illustrated Guides
                ForEach(topics) { topic in
                    let isOpen = (expandedSection == topic.id)
                    VStack(alignment: .leading, spacing: 0) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                expandedSection = isOpen ? nil : topic.id
                            }
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(topic.accent.opacity(0.18))
                                        .frame(width: 38, height: 38)
                                    Image(systemName: topic.icon)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(topic.accent)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(topic.title)
                                        .font(.subheadline.bold())
                                        .foregroundColor(t.primaryText)
                                    Text(topic.subtitle)
                                        .font(.caption)
                                        .foregroundColor(t.secondaryText)
                                        .lineLimit(2)
                                }
                                Spacer(minLength: 4)
                                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                                    .font(.caption.bold())
                                    .foregroundColor(t.gold)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if isOpen {
                            Divider()
                                .padding(.vertical, 10)

                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(Array(topic.bullets.enumerated()), id: \.offset) { _, item in
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.heading)
                                            .font(.caption.bold())
                                            .foregroundColor(topic.accent)
                                        Text(item.detail)
                                            .font(.caption)
                                            .foregroundColor(t.primaryText.opacity(0.92))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(10)
                                    .background(t.panelSurface.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                                }

                                if let label = topic.actionLabel, let tab = topic.actionTab {
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.16)) {
                                            router.activeTab = tab
                                        }
                                    } label: {
                                        Label(label, systemImage: "arrow.right.circle.fill")
                                    }
                                    .buttonStyle(PMDActionButtonStyle(prominent: true, compact: true))
                                }
                            }
                        }
                    }
                    .pmdCard()
                }
            }
            .padding()
            .padding(.bottom, 16)
        }
        .background(PMDAtmosphericBackground())
    }

    private func quickBadge(icon: String, label: String, color: Color, t: PMDAppTheme) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline.bold())
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(t.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(t.panelSurface.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
    }
}
