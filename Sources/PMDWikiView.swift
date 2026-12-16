import SwiftUI

enum WikiCategory: String, CaseIterable, Identifiable {
    case starters = "Starters"
    case dungeons = "Dungeons"
    case bosses = "Bosses"
    case items = "Items & Gummis"
    case iqSkills = "IQ & Ranks"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .starters: return "pawprint.fill"
        case .dungeons: return "map.fill"
        case .bosses:   return "flame.fill"
        case .items:    return "bag.fill"
        case .iqSkills: return "brain.head.profile"
        }
    }
}

struct WikiStarterEntry: Identifiable, Codable {
    let id: Int
    let name: String
    let type: String
    let iqGroup: String
    let role: String
    let signatureMove: String
    let notes: String
}

struct WikiDungeonEntry: Identifiable, Codable {
    let id: String
    let name: String
    let arc: String
    let floors: String
    let boss: String
    let keyLoot: String
    let tips: String
}

struct WikiBossEntry: Identifiable, Codable {
    let id: Int
    let name: String
    let location: String
    let hp: String
    let types: String
    let strategy: String
}

struct WikiItemEntry: Identifiable, Codable {
    let id: String
    let name: String
    let category: String
    let effect: String
    let howToGet: String
}

struct WikiIQGroupEntry: Identifiable, Codable {
    let id: String
    let group: String
    let notableMembers: String
    let standoutSkills: String
}

struct WikiRankEntry: Identifiable, Codable {
    let id: Int
    let rank: String
    let points: String
    let storageSlots: String
}

struct PMDWikiSnapshot: Codable {
    let starters: [WikiStarterEntry]
    let dungeons: [WikiDungeonEntry]
    let bosses: [WikiBossEntry]
    let items: [WikiItemEntry]
    let iqGroups: [WikiIQGroupEntry]
    let ranks: [WikiRankEntry]
}

struct PMDWikiDatabase {
    static let allSpriteDexIDs: [(Int, String)] = [
        (1, "Bulbasaur"), (4, "Charmander"), (7, "Squirtle"), (25, "Pikachu"),
        (37, "Vulpix"), (52, "Meowth"), (54, "Psyduck"), (104, "Cubone"),
        (133, "Eevee"), (152, "Chikorita"), (155, "Cyndaquil"), (158, "Totodile"),
        (231, "Phanpy"), (252, "Treecko"), (255, "Torchic"), (258, "Mudkip"),
        (300, "Skitty"), (387, "Turtwig"), (390, "Chimchar"), (393, "Piplup"),
        (403, "Shinx"), (446, "Munchlax"), (447, "Riolu"),
        (40, "Wigglytuff"), (441, "Chatot"), (253, "Grovyle"), (477, "Dusknoir"),
        (483, "Dialga"), (484, "Palkia"), (491, "Darkrai"), (492, "Shaymin"),
        (490, "Manaphy"), (488, "Cresselia"), (384, "Rayquaza"), (150, "Mewtwo")
    ]

    static let starters: [WikiStarterEntry] = [
        WikiStarterEntry(id: 25, name: "Pikachu", type: "Electric", iqGroup: "D", role: "Hero / Partner", signatureMove: "Discharge / Agility", notes: "Room-wide Discharge + Agility makes Pikachu one of the strongest story & Monster House clearers."),
        WikiStarterEntry(id: 447, name: "Riolu", type: "Fighting", iqGroup: "C", role: "Hero Only", signatureMove: "Focus Punch / Force Palm", notes: "Exclusive to Explorers of Sky! High offenses and IQ Group C (Concentrator, Intimidator)."),
        WikiStarterEntry(id: 403, name: "Shinx", type: "Electric", iqGroup: "C", role: "Hero / Partner", signatureMove: "Discharge / Crunch", notes: "Exclusive to Explorers of Sky! Intimidate ability + room-wide Discharge."),
        WikiStarterEntry(id: 37, name: "Vulpix", type: "Fire", iqGroup: "G", role: "Hero / Partner", signatureMove: "Imprison / Flamethrower", notes: "Exclusive to Explorers of Sky! Imprison completely shuts down tough bosses like Dialga."),
        WikiStarterEntry(id: 133, name: "Eevee", type: "Normal", iqGroup: "F", role: "Hero / Partner", signatureMove: "Adaptability Tackle / Shadow Ball", notes: "Exclusive to Explorers of Sky! Adaptability doubles STAB damage; note Run Away at low HP."),
        WikiStarterEntry(id: 231, name: "Phanpy", type: "Ground", iqGroup: "E", role: "Hero / Partner", signatureMove: "Rollout / Earthquake", notes: "Exclusive to Explorers of Sky! Multi-hit Rollout shreds bosses; Pickup finds extra items."),
        WikiStarterEntry(id: 300, name: "Skitty", type: "Normal", iqGroup: "G", role: "Hero / Partner", signatureMove: "DoubleSlap / Sing / Blizzard", notes: "Normalize boosts every move with STAB; DoubleSlap + Sing trivializes boss fights."),
        WikiStarterEntry(id: 1, name: "Bulbasaur", type: "Grass / Poison", iqGroup: "F", role: "Hero / Partner", signatureMove: "Sleep Powder / Razor Leaf", notes: "Sleep Powder + Razor Leaf crits + immunity to poison make dungeons effortless."),
        WikiStarterEntry(id: 4, name: "Charmander", type: "Fire", iqGroup: "C", role: "Hero / Partner", signatureMove: "Smokescreen / Heat Wave", notes: "Smokescreen inflicts Whiffer status on bosses, preventing them from landing hits."),
        WikiStarterEntry(id: 7, name: "Squirtle", type: "Water", iqGroup: "E", role: "Hero / Partner", signatureMove: "Bubble / Hydro Pump / Blizzard", notes: "High bulk and access to Blizzard TM for full-room clearing."),
        WikiStarterEntry(id: 152, name: "Chikorita", type: "Grass", iqGroup: "H", role: "Hero / Partner", signatureMove: "Razor Leaf / Aromatherapy", notes: "IQ Group H grants Fast Friend & Map Surveyor; great team support."),
        WikiStarterEntry(id: 155, name: "Cyndaquil", type: "Fire", iqGroup: "C", role: "Hero / Partner", signatureMove: "Smokescreen / Lava Plume", notes: "Smokescreen + Lava Plume makes boss fights and Monster Houses safe."),
        WikiStarterEntry(id: 158, name: "Totodile", type: "Water", iqGroup: "E", role: "Hero / Partner", signatureMove: "Ice Fang / Crunch / Blizzard", notes: "Strong physical movepool with Ice Fang for Grass/Dragon coverage."),
        WikiStarterEntry(id: 252, name: "Treecko", type: "Grass", iqGroup: "D", role: "Hero / Partner", signatureMove: "Agility / Giga Drain / Bullet Seed", notes: "Agility + multi-hit Bullet Seed gives unmatched boss DPS."),
        WikiStarterEntry(id: 255, name: "Torchic", type: "Fire", iqGroup: "C", role: "Hero / Partner", signatureMove: "Mirror Move / Flamethrower", notes: "Mirror Move reflects boss attacks back while nullifying incoming damage."),
        WikiStarterEntry(id: 258, name: "Mudkip", type: "Water", iqGroup: "E", role: "Hero / Partner", signatureMove: "Endeavor / Mud-Slap / Blizzard", notes: "Mud-Slap drops boss accuracy; Endeavor chunks high-HP bosses."),
        WikiStarterEntry(id: 387, name: "Turtwig", type: "Grass", iqGroup: "E", role: "Hero / Partner", signatureMove: "Razor Leaf / Synthesis / Bite", notes: "Tanky frontline starter with reliable self-healing."),
        WikiStarterEntry(id: 390, name: "Chimchar", type: "Fire", iqGroup: "C", role: "Hero / Partner", signatureMove: "Fury Swipes / Flamethrower", notes: "Multi-hit Fury Swipes + Nasty Plot scales rapidly."),
        WikiStarterEntry(id: 393, name: "Piplup", type: "Water", iqGroup: "F", role: "Hero / Partner", signatureMove: "BubbleBeam / Drill Peck / Blizzard", notes: "IQ Group F gives Gap Prober and great coverage."),
        WikiStarterEntry(id: 446, name: "Munchlax", type: "Normal", iqGroup: "E", role: "Partner Only", signatureMove: "Metronome / Body Slam", notes: "High HP pool; Pickup ability generates free items every floor."),
        WikiStarterEntry(id: 52, name: "Meowth", type: "Normal", iqGroup: "G", role: "Partner Only", signatureMove: "Fake Out / Fury Swipes", notes: "Technician boosts Fake Out & Fury Swipes; Pickup finds extra loot.")
    ]

    static let dungeons: [WikiDungeonEntry] = [
        WikiDungeonEntry(id: "d1", name: "Beach Cave", arc: "Main Story (Ch. 1)", floors: "B1F–B4F + Pit", boss: "Koffing & Zubat", keyLoot: "Relic Fragment (Story)", tips: "Bring an Oran Berry; Koffing uses Poison Gas."),
        WikiDungeonEntry(id: "d2", name: "Apple Woods", arc: "Main Story (Ch. 6)", floors: "1F–12F", boss: "None (Event)", keyLoot: "Perfect Apples, Gummis", tips: "Great early dungeon to farm Apples and Bug/Grass Gummis."),
        WikiDungeonEntry(id: "d3", name: "Steam Cave", arc: "Main Story (Ch. 10)", floors: "1F–8F + Upper 7F", boss: "Groudon (Illusion)", keyLoot: "Red/Fire Gummis", tips: "Water and Grass moves hit Groudon hard; bring Pecha Berries."),
        WikiDungeonEntry(id: "d4", name: "Crystal Crossing", arc: "Main Story (Ch. 13)", floors: "B1F–B13F", boss: "Grovyle", keyLoot: "Joy Seeds, TMs", tips: "Grovyle is fast; use Sleep Seeds or X-Eye Seeds immediately."),
        WikiDungeonEntry(id: "d5", name: "Treeshroud Forest", arc: "Main Story (Ch. 16)", floors: "1F–20F", boss: "None", keyLoot: "High EXP, Gummis", tips: "Time is stopped here—no natural HP regen on early floors, pack Oran Berries."),
        WikiDungeonEntry(id: "d6", name: "Temporal Tower", arc: "Main Story Finale (Ch. 19)", floors: "1F–13F + Spire 10F", boss: "Primal Dialga", keyLoot: "Time Gears", tips: "Watch out for Porygon-Z's Discharge in Monster Houses! Bring Reviver Seeds & Vile/Violent Seeds."),
        WikiDungeonEntry(id: "d7", name: "Mystifying Forest", arc: "Post-Game (Graduation)", floors: "1F–13F + Clearing", boss: "Wigglytuff & Guild", keyLoot: "Secret Rank Unlock", tips: "Wigglytuff has huge HP and DoubleSlap; use AoE or status seeds."),
        WikiDungeonEntry(id: "d8", name: "Aegis Cave", arc: "Post-Game (Team Charm)", floors: "Ice / Rock / Steel / Pit", boss: "Regigigas, Hitmonlee, Bronzong", keyLoot: "Unown Stones (I, C, E, R, O, K, S, T, L)", tips: "Farm Unown Stones spelling ICE, ROCK, and STEEL before entering each seal."),
        WikiDungeonEntry(id: "d9", name: "Dark Crater", arc: "Post-Game Finale", floors: "B1F–B15F + Deep B14F", boss: "Darkrai & Rhyperior Crew", keyLoot: "Fire/Dark Gummis", tips: "Cresselia is forced into your party—give her a Joy Ribbon/Defensive Scarf & Reviver Seeds."),
        WikiDungeonEntry(id: "d10", name: "Sky Peak", arc: "Special / Post-Game", floors: "1st–9th Station + Summit", boss: "Grimer & Muk Mob", keyLoot: "Sky Gifts, Gracidea", tips: "Unlock Shaymin recruitment and Gracidea Flower (Sky Forme) at the summit."),
        WikiDungeonEntry(id: "d11", name: "Seven Treasures Dungeons", arc: "Post-Game Legends", floors: "19F–49F", boss: "Kyogre, Groudon, Rayquaza, Articuno, Giratina, Mewtwo, Heatran", keyLoot: "7 Treasure Instruments (+Recruit Boost)", tips: "Unlocked via Challenge Letter Wonder Mail S or Café Bottle missions."),
        WikiDungeonEntry(id: "d12", name: "Zero Isle South & Destiny Tower", arc: "Ultimate Challenge", floors: "B1F–B99F / 1F–99F", boss: "None (Reach Top/Bottom)", keyLoot: "Space Globe, Pass Scarf, Golden Mask", tips: "Resets level to 1 with no items/money allowed. Drifblim, Smoochum, and Rotom excel here.")
    ]

    static let bosses: [WikiBossEntry] = [
        WikiBossEntry(id: 483, name: "Primal Dialga", location: "Temporal Pinnacle", hp: "~800 HP", types: "Steel / Dragon", strategy: "Roar of Time hits the whole room. Throw a Vile Seed + Sleep/X-Eye Seed on Turn 1, then boost with Violent Seed."),
        WikiBossEntry(id: 40, name: "Guildmaster Wigglytuff & Guild", location: "Mystifying Forest Clearing", hp: "~650 HP (Wigglytuff)", types: "Normal / Fairy", strategy: "Chatot, Sunflora, Loudred, and Diglett swarm you. Use Blizzard/Discharge/Heat Wave + Totter Orb or Foe-Hold Orb."),
        WikiBossEntry(id: 491, name: "Darkrai & Minions", location: "Dark Crater Pit", hp: "~700 HP (Darkrai)", types: "Dark", strategy: "Rhyperior has LightningRod (blocks Electric!). Use Blinker/X-Eye Seeds on Darkrai and protect Cresselia."),
        WikiBossEntry(id: 484, name: "Palkia", location: "Spacial Rift Bottom", hp: "~750 HP", types: "Water / Dragon", strategy: "Spacial Rend is deadly; Palkia starts in a corridor—use Smokescreen or Sleep Seeds immediately."),
        WikiBossEntry(id: 486, name: "Regigigas & Guardians", location: "Aegis Cave Pit", hp: "~600 HP", types: "Normal", strategy: "Clear the 4 Hitmonlee and 4 Bronzong with room moves or Petrify/Foe-Hold Orbs before focusing Regigigas."),
        WikiBossEntry(id: 253, name: "Grovyle", location: "Crystal Crossing", hp: "~450 HP", types: "Grass", strategy: "Leaf Blade hits hard. Use Fire/Ice/Flying moves or Stun/Sleep Seeds.")
    ]

    static let items: [WikiItemEntry] = [
        WikiItemEntry(id: "i1", name: "Wonder Gummi", category: "Gummi / IQ", effect: "+15 IQ to ANY Pokémon type (and huge stat boosts at Spinda's Café).", howToGet: "Wonder Mail S, Zero Isle, Marine Resort"),
        WikiItemEntry(id: "i2", name: "Type Gummis (17 Colors)", category: "Gummi / IQ", effect: "Matching type: +7 IQ | Super-effective: +4 IQ | Neutral: +3 IQ | Not very effective: +2 IQ | No effect: +1 IQ.", howToGet: "Kecleon Shops, Dungeons, Spinda's Café"),
        WikiItemEntry(id: "i3", name: "Golden Mask / Amber Tear", category: "Recruit Gear", effect: "Increases Pokémon recruitment rate by +24% (stacks with Friend Bow +10% and Fast Friend +1%).", howToGet: "Zero Isle North B75F / Zero Isle West B40F"),
        WikiItemEntry(id: "i4", name: "Secret Slab & Mystery Part", category: "Legend Unlocks", effect: "Carry in Treasure Bag to spawn Mew, Celebi, Lugia, Ho-Oh, Latios, Latias, Darkrai, and Deoxys in dungeons.", howToGet: "Challenge Letter Missions or Wonder Mail S"),
        WikiItemEntry(id: "i5", name: "Space Globe", category: "Exclusive 3★", effect: "Doubles the power of ALL moves used by the holder (regardless of type).", howToGet: "Destiny Tower 99F or Spinda's Café Swap"),
        WikiItemEntry(id: "i6", name: "X-Ray Specs", category: "Held Item", effect: "Reveals all enemies and items on the entire floor map.", howToGet: "Kecleon Shops, Treasure Boxes"),
        WikiItemEntry(id: "i7", name: "Mobile Scarf", category: "Held Item", effect: "Allows walking through walls and over water/lava (burns Belly faster).", howToGet: "Kecleon Shops, Post-Game Dungeons"),
        WikiItemEntry(id: "i8", name: "Reviver Seed & Golden Seed", category: "Seeds", effect: "Reviver Seed automatically revives a fainted teammate with full HP/PP. Golden Seed grants +1 Level immediately.", howToGet: "Kecleon Shops, Wonder Mail S Presets")
    ]

    static let iqGroups: [WikiIQGroupEntry] = [
        WikiIQGroupEntry(id: "A", group: "IQ Group A (All-Rounders)", notableMembers: "Dialga, Palkia, Giratina, Mewtwo, Rayquaza, Arceus", standoutSkills: "All-Terrain Hiker, Map Surveyor, Stair Sensor, Bodyguard"),
        WikiIQGroupEntry(id: "B", group: "IQ Group B (Supporters)", notableMembers: "Jigglypuff, Wigglytuff, Togepi, Cresselia, Shaymin, Celebi", standoutSkills: "Fast Friend (+Recruit), Gap Prober, Map Surveyor, PP Saver"),
        WikiIQGroupEntry(id: "C", group: "IQ Group C (Heavy Hitters)", notableMembers: "Charmander, Cyndaquil, Torchic, Chimchar, Shinx, Riolu", standoutSkills: "Concentrator, Intimidator, Aggressor, Pierce Hurler"),
        WikiIQGroupEntry(id: "D", group: "IQ Group D (Speedsters)", notableMembers: "Pikachu, Treecko, Sneasel, Grovyle, Scyther, Latios", standoutSkills: "Trap Seer, Quick Dodger, Stair Sensor, PP Saver"),
        WikiIQGroupEntry(id: "E", group: "IQ Group E (Tanks)", notableMembers: "Squirtle, Totodile, Mudkip, Turtwig, Phanpy, Munchlax", standoutSkills: "Brick-Tough (+HP), Bodyguard, Intimidator, Nonsleeper"),
        WikiIQGroupEntry(id: "F", group: "IQ Group F (Tacticians)", notableMembers: "Bulbasaur, Eevee, Piplup, Alakazam, Gengar, Lucario", standoutSkills: "Gap Prober, Concentrator, PP Saver, Nontraitor"),
        WikiIQGroupEntry(id: "G", group: "IQ Group G (Scouts)", notableMembers: "Vulpix, Meowth, Skitty, Espeon, Umbreon, Manaphy", standoutSkills: "Trap Seer, Map Surveyor, Stair Sensor, Fast Friend"),
        WikiIQGroupEntry(id: "H", group: "IQ Group H (Healers)", notableMembers: "Chikorita, Chansey, Lapras, Gardevoir, Gallade", standoutSkills: "Fast Friend, Map Surveyor, Brick-Tough, Concentrator")
    ]

    static let ranks: [WikiRankEntry] = [
        WikiRankEntry(id: 1, rank: "Normal Rank", points: "0 pts", storageSlots: "80 items"),
        WikiRankEntry(id: 2, rank: "Bronze Rank", points: "100 pts", storageSlots: "120 items"),
        WikiRankEntry(id: 3, rank: "Silver Rank", points: "400 pts", storageSlots: "160 items"),
        WikiRankEntry(id: 4, rank: "Gold Rank", points: "1,600 pts", storageSlots: "200 items"),
        WikiRankEntry(id: 5, rank: "Diamond Rank", points: "3,200 pts", storageSlots: "240 items"),
        WikiRankEntry(id: 6, rank: "Super Rank", points: "6,000 pts", storageSlots: "280 items"),
        WikiRankEntry(id: 7, rank: "Ultra Rank", points: "10,000 pts", storageSlots: "320 items"),
        WikiRankEntry(id: 8, rank: "Hyper Rank", points: "15,000 pts", storageSlots: "400 items"),
        WikiRankEntry(id: 9, rank: "Master Rank", points: "22,500 pts", storageSlots: "560 items"),
        WikiRankEntry(id: 10, rank: "Master ★ Rank", points: "35,000 pts", storageSlots: "720 items"),
        WikiRankEntry(id: 11, rank: "Master ★★ Rank", points: "50,000 pts", storageSlots: "880 items"),
        WikiRankEntry(id: 12, rank: "Master ★★★ Rank", points: "70,000 pts", storageSlots: "960 items"),
        WikiRankEntry(id: 13, rank: "Guildmaster Rank", points: "100,000 pts", storageSlots: "1,000 items")
    ]

    static var snapshot: PMDWikiSnapshot {
        PMDWikiSnapshot(starters: starters, dungeons: dungeons, bosses: bosses, items: items, iqGroups: iqGroups, ranks: ranks)
    }
}

struct PMDWikiView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    @State private var selectedCategory: WikiCategory = .starters
    @State private var searchText: String = ""

    var body: some View {
        let t = themeMgr.current
        VStack(spacing: 10) {
            // Category Pill Selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(WikiCategory.allCases) { cat in
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) {
                                selectedCategory = cat
                            }
                        } label: {
                            Label(cat.rawValue, systemImage: cat.icon)
                                .font(.caption.bold())
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(selectedCategory == cat ? t.accent : t.cardBackground)
                                .foregroundColor(selectedCategory == cat ? (t.isLight ? .white : .black) : t.primaryText)
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(t.cardBorder, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.top, 8)

            // Search Bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(t.secondaryText)
                TextField("Search \(selectedCategory.rawValue)...", text: $searchText)
                    .foregroundColor(t.primaryText)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(t.secondaryText)
                    }
                }
            }
            .padding(10)
            .background(t.cardBackground)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder, lineWidth: 1))
            .padding(.horizontal)

            // Offline Cache Status Strip
            HStack {
                Label("Offline Archive Cached", systemImage: "checkmark.seal.fill")
                    .font(.caption2.bold())
                    .foregroundColor(t.gold)
                Spacer()
                Button {
                    Task { await syncMgr.startInitialSyncIfNeeded(force: true) }
                } label: {
                    Label("Re-sync Portraits", systemImage: "arrow.clockwise")
                        .font(.caption2.bold())
                        .foregroundColor(t.accent)
                }
            }
            .padding(.horizontal, 18)

            ScrollView {
                VStack(spacing: 12) {
                    switch selectedCategory {
                    case .starters:
                        ForEach(filteredStarters) { s in
                            HStack(alignment: .top, spacing: 12) {
                                CachedPokemonPortrait(dexID: s.id, fallbackSymbol: "pawprint.fill", size: 58)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(s.name)
                                            .font(.headline)
                                            .foregroundColor(t.primaryText)
                                        Spacer()
                                        Text("IQ \(s.iqGroup)")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 3)
                                            .background(t.gold.opacity(0.22))
                                            .foregroundColor(t.gold)
                                            .cornerRadius(6)
                                    }
                                    Text("\(s.type) • \(s.role)")
                                        .font(.caption.bold())
                                        .foregroundColor(t.accent)
                                    Text("Key Moves: \(s.signatureMove)")
                                        .font(.caption2.bold())
                                        .foregroundColor(t.secondaryText)
                                    Text(s.notes)
                                        .font(.caption)
                                        .foregroundColor(t.primaryText.opacity(0.9))
                                }
                            }
                            .pmdCard()
                        }

                    case .dungeons:
                        ForEach(filteredDungeons) { d in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(d.name)
                                        .font(.headline)
                                    Spacer()
                                    Text(d.floors)
                                        .font(.caption.bold())
                                        .foregroundColor(t.gold)
                                }
                                Text(d.arc)
                                    .font(.caption.bold())
                                    .foregroundColor(t.accent)
                                Text("Boss: \(d.boss)  •  Loot: \(d.keyLoot)")
                                    .font(.caption2.bold())
                                    .foregroundColor(t.secondaryText)
                                Text(d.tips)
                                    .font(.caption)
                            }
                            .pmdCard()
                        }

                    case .bosses:
                        ForEach(filteredBosses) { b in
                            HStack(alignment: .top, spacing: 12) {
                                CachedPokemonPortrait(dexID: b.id, fallbackSymbol: "flame.fill", size: 58)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(b.name)
                                            .font(.headline)
                                        Spacer()
                                        Text(b.hp)
                                            .font(.caption.bold())
                                            .foregroundColor(t.gold)
                                    }
                                    Text("\(b.location) • \(b.types)")
                                        .font(.caption.bold())
                                        .foregroundColor(t.accent)
                                    Text(b.strategy)
                                        .font(.caption)
                                }
                            }
                            .pmdCard()
                        }

                    case .items:
                        ForEach(filteredItems) { item in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(item.name)
                                        .font(.headline)
                                    Spacer()
                                    Text(item.category)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(t.accent.opacity(0.2))
                                        .foregroundColor(t.accent)
                                        .cornerRadius(6)
                                }
                                Text(item.effect)
                                    .font(.caption)
                                Text("Location: \(item.howToGet)")
                                    .font(.caption2.bold())
                                    .foregroundColor(t.gold)
                            }
                            .pmdCard()
                        }

                    case .iqSkills:
                        VStack(alignment: .leading, spacing: 8) {
                            Text("IQ Groups (A–H)")
                                .font(.headline)
                                .foregroundColor(t.gold)
                            ForEach(filteredIQ) { g in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(g.group)
                                        .font(.subheadline.bold())
                                        .foregroundColor(t.accent)
                                    Text("Standout Skills: \(g.standoutSkills)")
                                        .font(.caption.bold())
                                    Text("Notable Pokémon: \(g.notableMembers)")
                                        .font(.caption2)
                                        .foregroundColor(t.secondaryText)
                                }
                                .pmdCard()
                            }

                            Text("Explorer Ranks & Treasure Storage")
                                .font(.headline)
                                .foregroundColor(t.gold)
                                .padding(.top, 6)
                            ForEach(PMDWikiDatabase.ranks) { r in
                                HStack {
                                    Text(r.rank)
                                        .font(.subheadline.bold())
                                    Spacer()
                                    Text("\(r.points) • \(r.storageSlots)")
                                        .font(.caption.bold())
                                        .foregroundColor(t.accent)
                                }
                                .pmdCard()
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
        .background(t.background.ignoresSafeArea())
    }

    private var filteredStarters: [WikiStarterEntry] {
        searchText.isEmpty ? PMDWikiDatabase.starters : PMDWikiDatabase.starters.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.type.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredDungeons: [WikiDungeonEntry] {
        searchText.isEmpty ? PMDWikiDatabase.dungeons : PMDWikiDatabase.dungeons.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.boss.localizedCaseInsensitiveContains(searchText) || $0.keyLoot.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredBosses: [WikiBossEntry] {
        searchText.isEmpty ? PMDWikiDatabase.bosses : PMDWikiDatabase.bosses.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.location.localizedCaseInsensitiveContains(searchText) || $0.strategy.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredItems: [WikiItemEntry] {
        searchText.isEmpty ? PMDWikiDatabase.items : PMDWikiDatabase.items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.effect.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredIQ: [WikiIQGroupEntry] {
        searchText.isEmpty ? PMDWikiDatabase.iqGroups : PMDWikiDatabase.iqGroups.filter {
            $0.group.localizedCaseInsensitiveContains(searchText) || $0.notableMembers.localizedCaseInsensitiveContains(searchText) || $0.standoutSkills.localizedCaseInsensitiveContains(searchText)
        }
    }
}
