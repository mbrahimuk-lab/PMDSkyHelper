import SwiftUI

enum WikiCategory: String, CaseIterable, Identifiable {
    case story = "Walkthrough (Ch. 1–28)"
    case pokedex = "Pokédex (493)"
    case items = "Items & PMD Sprites"
    case dungeons = "Dungeons & Bosses"
    case episodes = "Special Episodes (5)"
    case mechanics = "IQ, Quiz & Mechanics"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .story:     return "book.pages.fill"
        case .pokedex:   return "square.grid.2x2.fill"
        case .items:     return "bag.fill"
        case .dungeons:  return "map.fill"
        case .episodes:  return "film.stack.fill"
        case .mechanics: return "brain.head.profile"
        }
    }
}

enum PokedexFilter: String, CaseIterable, Identifiable {
    case all = "All (493)"
    case starters = "Starters (21)"
    case legends = "Legends"
    case secretSlab = "Secret Slab"
    var id: String { rawValue }
}

// Unified Hyperlinked Wiki Article Model
enum WikiArticleTarget: Hashable, Identifiable {
    case pokemon(BundledPokemonEntry)
    case item(WikiItemEntry)
    case chapter(StoryChapterGuide)
    case dungeon(WikiDungeonEntry)
    case boss(WikiBossEntry)
    case episode(SpecialEpisodeArticle)

    var id: String {
        switch self {
        case .pokemon(let p): return "poke_\(p.id)"
        case .item(let i):    return "item_\(i.id)"
        case .chapter(let c): return "chap_\(c.id)"
        case .dungeon(let d): return "dung_\(d.id)"
        case .boss(let b):    return "boss_\(b.id)"
        case .episode(let e): return "epis_\(e.id)"
        }
    }
}

struct BundledPokemonEntry: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let types: [String]
    let iqGroup: String
    let hp: Int
    let atk: Int
    let def: Int
    let spAtk: Int
    let spDef: Int
    let spd: Int
    let baseRecruitRate: Double
    let recruitNote: String
}

struct WikiStarterEntry: Identifiable, Codable {
    let id: Int
    let name: String
    let type: String
    let iqGroup: String
    let role: String
    let nature: String
    let auraColor: String
    let signatureMove: String
    let notes: String
}

struct WikiDungeonEntry: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let arc: String
    let floors: String
    let rules: String
    let boss: String
    let keyLoot: String
    let tips: String
    let overview: String
    let relatedLinks: [String]
}

struct WikiBossEntry: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let location: String
    let hp: String
    let types: String
    let strategy: String
    let moveset: String
    let relatedLinks: [String]
}

struct WikiItemEntry: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let spriteKey: String
    let category: String
    let buyPrice: String
    let effect: String
    let fullArticle: String
    let howToGet: String
    let relatedLinks: [String]
}

struct SpecialEpisodeArticle: Identifiable, Codable, Hashable {
    let id: String
    let number: String
    let title: String
    let protagonist: String
    let protagonistDexID: Int
    let unlockRequirement: String
    let dungeons: String
    let storySummary: String
    let keyTips: String
    let rewards: String
    let relatedLinks: [String]
}

struct WikiIQGroupEntry: Identifiable, Codable {
    let id: String
    let group: String
    let notableMembers: String
    let standoutSkills: String
}

struct PMDWikiDatabase {
    static let starterIDs: Set<Int> = [1, 4, 7, 25, 37, 52, 133, 152, 155, 158, 231, 252, 255, 258, 300, 387, 390, 393, 403, 446, 447]
    static let legendIDs: Set<Int> = [144, 145, 146, 150, 151, 243, 244, 245, 249, 250, 251, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493]
    static let secretSlabIDs: Set<Int> = [150, 151, 243, 244, 245, 249, 250, 251, 380, 381, 385, 386, 491]

    static let pokedex: [BundledPokemonEntry] = {
        if let url = Bundle.main.url(forResource: "pmd_pokedex_493", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([BundledPokemonEntry].self, from: data),
           !decoded.isEmpty {
            return decoded
        }
        return PMDGameData.pokemon.map {
            BundledPokemonEntry(id: $0.id, name: $0.name, types: ["Normal"], iqGroup: "A", hp: 65, atk: 65, def: 65, spAtk: 65, spDef: 65, spd: 65, baseRecruitRate: 8.2, recruitNote: "Standard dungeon recruitment.")
        }
    }()

    static func pokemonName(for dexID: Int) -> String {
        pokedex.first(where: { $0.id == dexID })?.name ?? "Pokémon #\(dexID)"
    }

    // Resolve any hyperlinked article name across Pokémon, Items, Bosses, Dungeons, Chapters, and Special Episodes
    static func resolveArticle(named query: String) -> WikiArticleTarget? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if let item = items.first(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return .item(item)
        }
        if let boss = bosses.first(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return .boss(boss)
        }
        if let ep = specialEpisodes.first(where: { $0.title.caseInsensitiveCompare(q) == .orderedSame || "\($0.number): \($0.title)".caseInsensitiveCompare(q) == .orderedSame }) {
            return .episode(ep)
        }
        if let dung = dungeons.first(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return .dungeon(dung)
        }
        if let poke = pokedex.first(where: { $0.name.caseInsensitiveCompare(q) == .orderedSame }) {
            return .pokemon(poke)
        }
        if let chap = PMDExtraData.fullWalkthrough.first(where: { $0.title.caseInsensitiveCompare(q) == .orderedSame || "\($0.chapter): \($0.title)".caseInsensitiveCompare(q) == .orderedSame }) {
            return .chapter(chap)
        }
        return nil
    }

    static let specialEpisodes: [SpecialEpisodeArticle] = [
        SpecialEpisodeArticle(
            id: "ep1", number: "Special Episode 1", title: "Bidoof's Wish",
            protagonist: "Bidoof (with Jirachi)", protagonistDexID: 399,
            unlockRequirement: "Complete Main Story Chapter 4 (Waterfall Cave).",
            dungeons: "Star Cave (B1F–B14F + Pit)",
            storySummary: "Set before your hero arrives in Treasure Town, Bidoof joins Wigglytuff's Guild as a clumsy rookie. Duped by Snover, Bidoof discovers the legendary Star Cave where Jirachi slumbers—and instead of wishing for power, wishes for new friends to join the Guild (leading directly to your hero and partner!).",
            keyTips: "Bidoof starts at Lv. 14 with Rollout and Defense Curl. Save Oran Berries and Reviver Seeds for the Jirachi boss battle at Star Cave Pit—Jirachi uses Confusion and Rest.",
            rewards: "Unlocks Star Cave in the main game and transfers all earned Poké and items to your main save file.",
            relatedLinks: ["Bidoof", "Jirachi", "Reviver Seed", "Oran Berry"]
        ),
        SpecialEpisodeArticle(
            id: "ep2", number: "Special Episode 2", title: "Igglybuff the Prodigy",
            protagonist: "Igglybuff (with Armaldo)", protagonistDexID: 174,
            unlockRequirement: "Complete Main Story Chapter 7 (Steam Cave / Groudon).",
            dungeons: "Murky Forest (8F) → Eastern Cave (10F) → Fortune Ravine (12F)",
            storySummary: "Discover the childhood origin of Guildmaster Wigglytuff! As a young Igglybuff, he befriends the outlaw explorer Armaldo, who teaches him how to explore dungeons before Nidoking and Magnezone arrest Armaldo.",
            keyTips: "Armaldo is an unstoppable Lv. 25+ tank who carries Igglybuff through every floor. Let Armaldo take the lead in Monster Houses.",
            rewards: "Reveals why Wigglytuff always carries a Defend Globe and treasures friendship above all else.",
            relatedLinks: ["Wigglytuff", "Armaldo", "Guildmaster Wigglytuff & Guild"]
        ),
        SpecialEpisodeArticle(
            id: "ep3", number: "Special Episode 3", title: "Today's \"Oh My Gosh\"",
            protagonist: "Sunflora (with Loudred)", protagonistDexID: 192,
            unlockRequirement: "Complete Main Story Chapter 11 (Crystal Crossing).",
            dungeons: "Spring Cave (Upper / Middle / Lower / Pit — 18F total)",
            storySummary: "Sunflora accepts a top-secret bounty from Magnezone to capture the 'Invincible Haunter' inside Spring Cave, whose Pain Split strategy has defeated every Guild member.",
            keyTips: "Haunter spams Pain Split and Confuse Ray. Bring Cheri/Persim Berries and use Razor Leaf / Bullet Seed at range before Haunter closes the gap.",
            rewards: "Transfers earned cash and items to your main file.",
            relatedLinks: ["Sunflora", "Haunter", "Reviver Seed"]
        ),
        SpecialEpisodeArticle(
            id: "ep4", number: "Special Episode 4", title: "Here Comes Team Charm!",
            protagonist: "Lopunny, Gardevoir & Medicham", protagonistDexID: 428,
            unlockRequirement: "Complete Main Story Chapter 15 (Treeshroud Forest).",
            dungeons: "Southern Jungle (11F) → Boulder Quarry (12F) → Limestone Cavern (10F)",
            storySummary: "Play as the famous treasure-hunting trio Team Charm as they race Team AWD (Weavile, Arbok, Drapion) to uncover a mysterious treasure chest in Limestone Cavern—only to discover Wigglytuff was already there!",
            keyTips: "You control all three members at high levels. Gardevoir's Confusion/Magical Leaf and Medicham's High Jump Kick tear through every floor.",
            rewards: "Transfers rare items and Poké to your main save.",
            relatedLinks: ["Lopunny", "Gardevoir", "Medicham", "Aegis Cave"]
        ),
        SpecialEpisodeArticle(
            id: "ep5", number: "Special Episode 5", title: "In the Future of Darkness",
            protagonist: "Grovyle & Dusknoir", protagonistDexID: 253,
            unlockRequirement: "Complete Main Story Chapter 20 (Defeat Primal Dialga).",
            dungeons: "Barren Valley (14F) → Dark Wasteland (9F) → Temporal Tower (13F) → Vast Ice Mountain (15F)",
            storySummary: "The emotional epilogue to the future timeline: after dragging Dusknoir back into the future, Grovyle discovers the planet is still paralyzed. Forming an uneasy alliance with Dusknoir, they climb Vast Ice Mountain to confront Primal Dialga—until Arceus spares the future timeline as a reward for saving the past!",
            keyTips: "Grovyle and Dusknoir start around Lv. 42–45. Link Dusknoir's Shadow Punch + Ice Punch and save Reviver Seeds for Primal Dialga at Vast Ice Mountain Pinnacle.",
            rewards: "Completes the canon story of Grovyle, Dusknoir, and Shiny Celebi.",
            relatedLinks: ["Grovyle", "Dusknoir", "Celebi", "Primal Dialga"]
        )
    ]

    static let items: [WikiItemEntry] = [
        WikiItemEntry(id: "i1", name: "Reviver Seed", spriteKey: "reviver_seed", category: "Seeds", buyPrice: "800 Poké", effect: "Automatically revives any fainted party member with full HP, restored PP, and cured status.", fullArticle: "The single most important survival item in Pokémon Mystery Dungeon: Explorers of Sky. Whenever any teammate (including guest escorts like Cresselia in Dark Crater) faints, a Reviver Seed in your Treasure Bag automatically activates, restoring full HP and PP. Note: Reviver Seeds do NOT work if held by a teammate—they must sit inside your Treasure Bag.", howToGet: "Kecleon Market, Marowak Dojo, Sentry Duty, Wonder Mail S", relatedLinks: ["Primal Dialga", "Dark Crater", "Temporal Tower"]),
        WikiItemEntry(id: "i2", name: "Golden Seed", spriteKey: "golden_seed", category: "Seeds", buyPrice: "6,000 Poké", effect: "Raises the consumer's Level by +5 immediately in Explorers of Sky.", fullArticle: "Upgraded in Explorers of Sky from +1 level (in Time/Darkness) to a massive +5 levels per seed. Eating a Golden Seed grants full level-up stat gains and move unlocks instantly.", howToGet: "Zero Isle Treasure Boxes, Wonder Mail S Presets", relatedLinks: ["Joy Seed", "Wonder Gummi"]),
        WikiItemEntry(id: "i3", name: "Joy Seed", spriteKey: "joy_seed", category: "Seeds", buyPrice: "3,000 Poké", effect: "Raises the consumer's Level by +1 immediately.", fullArticle: "A classic leveling seed that grants +1 immediate level with full stat increases. Can also be blended into a drink at Spinda's Café for an extra stat bonus.", howToGet: "Kecleon Shops, Treasure Boxes, Wonder Mail S", relatedLinks: ["Golden Seed"]),
        WikiItemEntry(id: "i4", name: "Pure Seed", spriteKey: "pure_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Warps the user directly to the stairs room on the current floor.", fullArticle: "Eating a Pure Seed teleports the consumer straight into the room containing the staircase. Invaluable for escaping Monster Houses on deep floors of Temporal Spire, Dark Crater, or Zero Isle.", howToGet: "Kecleon Shops, Dungeon Floors", relatedLinks: ["Temporal Tower", "Dark Crater"]),
        WikiItemEntry(id: "i5", name: "Violent Seed", spriteKey: "violent_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Maximizes Attack and Special Attack (+10 stages) for the rest of the floor.", fullArticle: "Eating a Violent Seed boosts both Attack and Special Attack to maximum (+10 stages) until you leave the floor. Combined with throwing a Vile Seed at a boss, your linked moves will deal over 4× normal damage.", howToGet: "Kecleon Shops, Boss Prep", relatedLinks: ["Vile Seed", "Primal Dialga", "Palkia"]),
        WikiItemEntry(id: "i6", name: "Vile Seed", spriteKey: "vile_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Throws at an enemy to drop Defense and Special Defense to minimum.", fullArticle: "Throwing a Vile Seed at a boss reduces both their Defense and Special Defense to the lowest possible stage. Always pair this with a Sleep Seed or X-Eye Seed on Turn 1 against Primal Dialga, Palkia, or Darkrai.", howToGet: "Kecleon Shops, Dungeon Floors", relatedLinks: ["Violent Seed", "Sleep Seed & X-Eye Seed", "Primal Dialga"]),
        WikiItemEntry(id: "i7", name: "Sleep Seed & X-Eye Seed", spriteKey: "sleep_seed", category: "Seeds", buyPrice: "350 Poké", effect: "Inflicts Sleep or Cross-Eyed status on a target boss for 4–6 turns.", fullArticle: "Bosses in Explorers of Sky are NOT immune to status seeds! Throwing a Sleep Seed puts Primal Dialga, Darkrai, or Palkia to sleep for several turns, while an X-Eye Seed makes them wander randomly and miss every attack.", howToGet: "Kecleon Shops, Early Dungeons", relatedLinks: ["Vile Seed", "Primal Dialga", "Darkrai & Minions"]),
        WikiItemEntry(id: "i8", name: "Oran Berry", spriteKey: "oran_berry", category: "Berries", buyPrice: "50 Poké", effect: "Restores 100 HP (or increases Max HP by +10 temporarily if eaten at full health).", fullArticle: "Unlike mainline Pokémon where Oran Berries heal 10 HP, in Explorers of Sky an Oran Berry restores a full 100 HP—making it essential from Beach Cave all the way to Dark Crater.", howToGet: "Every Dungeon, Kecleon Shops", relatedLinks: ["Reviver Seed", "Beach Cave"]),
        WikiItemEntry(id: "i9", name: "Blue Gummi", spriteKey: "blue_gummi", category: "Gummis & Drinks", buyPrice: "800 Poké", effect: "Grants +7 IQ to Water-types (+9 to +12 at Spinda's Café) and is required for Manaphy's story!", fullArticle: "Blue Gummis are Water-type Gummis. Aside from boosting Water-type IQ by +7 points per Gummi, you specifically need two Blue Gummis during Chapter 23 to feed baby Manaphy on the beach so it joins your team.", howToGet: "Kecleon Shops, Wonder Mail S Presets, Marine Resort", relatedLinks: ["Manaphy", "Wonder Gummi"]),
        WikiItemEntry(id: "i10", name: "Wonder Gummi", spriteKey: "wonder_gummi", category: "Gummis & Drinks", buyPrice: "1,500 Poké", effect: "Grants +15 IQ to ANY Pokémon regardless of type.", fullArticle: "The rarest and strongest Gummi in Explorers of Sky. Grants +15 IQ to every type, and blending one at Spinda's Café frequently triggers a Miracle/Jackpot drink that permanently raises multiple stats.", howToGet: "Marine Resort, Zero Isle, Wonder Mail S Presets", relatedLinks: ["Blue Gummi", "Riolu"]),
        WikiItemEntry(id: "i11", name: "Friend Bow", spriteKey: "friend_bow", category: "Recruit Gear", buyPrice: "3,500 Poké", effect: "Adds +10% recruitment bonus when held by the team leader.", fullArticle: "Equipping a Friend Bow on your team leader adds a flat +10% to your recruitment calculation when defeating wild Pokémon adjacent to the leader.", howToGet: "Mt. Travail, Spinda's Café Recycle Shop, Wonder Mail S", relatedLinks: ["Golden Mask / Amber Tear", "Kecleon"]),
        WikiItemEntry(id: "i12", name: "Golden Mask / Amber Tear", spriteKey: "golden_mask", category: "Recruit Gear", buyPrice: "9,999 Poké", effect: "Adds +24% recruitment bonus—mandatory to recruit Kecleon (-33.9% base rate).", fullArticle: "The strongest recruitment items in the game (+24% boost). Found at the bottom of Zero Isle North (B75F) and Zero Isle West (B40F), they are required to overcome Kecleon's -33.9% base recruit rate.", howToGet: "Zero Isle North B75F / Zero Isle West B40F", relatedLinks: ["Friend Bow", "Kecleon", "Zero Isle North / East / West"]),
        WikiItemEntry(id: "i13", name: "Secret Slab & Mystery Part", spriteKey: "secret_slab", category: "Legend Unlocks", buyPrice: "4,000 Poké", effect: "Keep in your Treasure Bag to make hidden legendaries spawn in post-game dungeons.", fullArticle: "Carrying either the Secret Slab or Mystery Part in your Treasure Bag unlocks hidden legendary spawns on specific dungeon floors: Mew (Mystery Jungle), Celebi (Mystifying Forest), Lugia (Surrounded Sea), Ho-Oh (Mt. Mistral), Latias & Latios (Spacial Rift / Happy Outlook), Darkrai (Crevice Cave / Miracle Sea), and Deoxys (Shimmer Hill).", howToGet: "Challenge Letter Missions or Wonder Mail S Presets", relatedLinks: ["Mew", "Celebi", "Lugia", "Darkrai"]),
        WikiItemEntry(id: "i14", name: "Escape, Luminous & Trawl Orbs", spriteKey: "trawl_orb", category: "Orbs", buyPrice: "150–300 Poké", effect: "Escape exits safely; Luminous reveals the floor; Trawl pulls every item on the floor to you.", fullArticle: "Wonder Orbs cannot be used in boss rooms, but in regular dungeon floors they save runs: Escape Orb lets you exit keeping all items and Poké, Luminous Orb reveals all enemies/items/stairs, and Trawl Orb pulls every item on the floor directly to your feet (warning: this also steals Kecleon Shop items and turns Kecleon hostile!).", howToGet: "Kecleon Shops, Dungeon Floors", relatedLinks: ["Foe-Hold & Cleanse Orbs", "Kecleon"]),
        WikiItemEntry(id: "i15", name: "Foe-Hold & Cleanse Orbs", spriteKey: "cleanse_orb", category: "Orbs", buyPrice: "300 Poké", effect: "Foe-Hold petrifies all enemies in the room; Cleanse unsticks Sticky-Trapped items.", fullArticle: "Foe-Hold Orbs freeze every enemy in the current room in place until attacked—the cleanest answer to Monster Houses. Cleanse Orbs restore all glued items in your bag after stepping on a Sticky Trap.", howToGet: "Kecleon Shops, Dungeon Floors", relatedLinks: ["Escape, Luminous & Trawl Orbs", "Guildmaster Wigglytuff & Guild"]),
        WikiItemEntry(id: "i16", name: "Gracidea", spriteKey: "gracidea", category: "Special", buyPrice: "Key Item", effect: "Transforms Shaymin into Sky Forme inside dungeons (Grass/Flying with Serene Grace).", fullArticle: "Obtained after completing the Sky Peak expedition in the post-game. Using the Gracidea inside a dungeon transforms Shaymin into Sky Forme for the rest of the dungeon, boosting its Speed and granting Serene Grace.", howToGet: "Sky Peak Summit / Shaymin Village", relatedLinks: ["Shaymin", "Sky Peak"])
    ]

    static let dungeons: [WikiDungeonEntry] = [
        WikiDungeonEntry(id: "d1", name: "Beach Cave", arc: "Main Story (Ch. 1)", floors: "B1F–B4F + Pit", rules: "Standard", boss: "Koffing & Zubat", keyLoot: "Relic Fragment, Oran Berries", tips: "Your very first dungeon. Great for quick 1-floor Wonder Mail S farming missions!", overview: "A seaside cavern just below Treasure Town where Koffing and Zubat hide after stealing your partner's Relic Fragment.", relatedLinks: ["Oran Berry", "Koffing", "Zubat"]),
        WikiDungeonEntry(id: "d2", name: "Temporal Tower", arc: "Main Story Finale (Ch. 19–20)", floors: "1F–13F + Spire 10F + Pinnacle", rules: "No SOS Rescue on 1st Clear", boss: "Primal Dialga", keyLoot: "Time Gears", tips: "Bring Pure Seeds for Temporal Spire Monster Houses and Vile/Violent/Sleep Seeds for Primal Dialga.", overview: "The crumbling tower floating above the Hidden Land that regulates the flow of time across the entire world.", relatedLinks: ["Primal Dialga", "Reviver Seed", "Pure Seed", "Vile Seed"]),
        WikiDungeonEntry(id: "d3", name: "Mystifying Forest", arc: "Post-Game (Ch. 21)", floors: "1F–13F + Clearing", rules: "Celebi spawns with Secret Slab", boss: "Guildmaster Wigglytuff & Guild", keyLoot: "Secret Rank Unlock", tips: "Bring a Foe-Hold Orb or room-clear move for the 8-member Guild battle at the clearing.", overview: "Site of Wigglytuff's Guild graduation exam—and the post-game home of Celebi (10F) when carrying a Secret Slab.", relatedLinks: ["Guildmaster Wigglytuff & Guild", "Celebi", "Secret Slab & Mystery Part"]),
        WikiDungeonEntry(id: "d4", name: "Aegis Cave", arc: "Post-Game (Ch. 24)", floors: "Ice / Rock / Steel / Pit", rules: "Unown Stone Seals", boss: "Regigigas, Hitmonlee & Bronzong", keyLoot: "Unown Stones (I, C, E, R, O, K, S, T, L)", tips: "Collect Unown Stones spelling ICE, ROCK, and STEEL to unlock each chamber.", overview: "An ancient ruin explored alongside Team Charm where Unown letter stones unlock the chambers of the legendary titans.", relatedLinks: ["Regigigas & Guardians", "Special Episode 4: Here Comes Team Charm!"]),
        WikiDungeonEntry(id: "d5", name: "Dark Crater", arc: "Post-Game Finale (Ch. 27)", floors: "B1F–B15F + Deep B14F + Pit", rules: "Cresselia Mandatory Guest", boss: "Darkrai & Rhyperior Crew", keyLoot: "Fire/Dark Gummis, Reviver Seeds", tips: "Do NOT rely on Electric moves in the boss fight—Rhyperior's LightningRod absorbs them all!", overview: "A volcanic abyss at the edge of the world where Darkrai attempts to lure your team into a dimensional trap.", relatedLinks: ["Darkrai & Minions", "Cresselia", "Reviver Seed"]),
        WikiDungeonEntry(id: "d6", name: "Sky Peak", arc: "Post-Game (Ch. 28)", floors: "1st–9th Station + Summit", rules: "Checkpoint Stations", boss: "Grimer & Muk Mob", keyLoot: "Sky Gifts, Gracidea Flower", tips: "Use Sky Gifts at Shaymin Village to send thank-you packages and boost friendship.", overview: "A towering mountain trail leading to Shaymin Village and the summit where the Gracidea blooms.", relatedLinks: ["Shaymin", "Gracidea"]),
        WikiDungeonEntry(id: "d7", name: "Zero Isle North / East / West", arc: "Ultimate Challenge", floors: "40F–75F", rules: "No EXP / Lv. 1 / Item Limits", boss: "None", keyLoot: "Golden Mask (North B75F), Amber Tear (West B40F)", tips: "North allows items and levels but disables EXP; West & East reset your level to 1.", overview: "Three brutal post-game challenge dungeons guarding the best recruitment items in Explorers of Sky.", relatedLinks: ["Golden Mask / Amber Tear", "Kecleon"])
    ]

    static let bosses: [WikiBossEntry] = [
        WikiBossEntry(id: 483, name: "Primal Dialga", location: "Temporal Pinnacle (Ch. 20)", hp: "~800 HP", types: "Steel / Dragon", strategy: "Turn 1: Throw a Vile Seed + Sleep Seed or X-Eye Seed. Turn 2: Eat a Violent Seed. Turn 3+: Unload linked Fighting/Ground moves before Dialga wakes up and uses Roar of Time.", moveset: "Roar of Time (full-room!), AncientPower, Dragon Claw, Metal Claw", relatedLinks: ["Dialga", "Vile Seed", "Violent Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 40, name: "Guildmaster Wigglytuff & Guild", location: "Mystifying Forest Clearing (Ch. 21)", hp: "~650 HP (Wigglytuff)", types: "Normal / Fairy", strategy: "You are outnumbered 8-to-2. Use a Foe-Hold Orb or Totter Orb on Turn 1, then hit the whole clearing with Blizzard, Discharge, or Heat Wave.", moveset: "DoubleSlap, Hyper Voice, Sing, Defense Curl", relatedLinks: ["Wigglytuff", "Foe-Hold & Cleanse Orbs"]),
        WikiBossEntry(id: 491, name: "Darkrai & Minions", location: "Dark Crater Pit (Ch. 27)", hp: "~700 HP (Darkrai)", types: "Dark", strategy: "Protect Cresselia! Rhyperior's LightningRod blocks all Electric moves, so use Blizzard, Heat Wave, or Focus Blast. Throw a Sleep/X-Eye Seed at Darkrai on Turn 1.", moveset: "Dark Void (room sleep!), Dark Pulse, Ominous Wind, Double Team", relatedLinks: ["Darkrai", "Cresselia", "Rhyperior", "Reviver Seed"]),
        WikiBossEntry(id: 484, name: "Palkia", location: "Spacial Rift Bottom (Ch. 26)", hp: "~750 HP", types: "Water / Dragon", strategy: "Palkia starts in a narrow corridor and uses Spacial Rend. Throw a Sleep Seed or use Smokescreen immediately, then boost with a Violent Seed.", moveset: "Spacial Rend, Dragon Claw, Water Pulse, AncientPower", relatedLinks: ["Palkia", "Violent Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 486, name: "Regigigas & Guardians", location: "Aegis Cave Pit (Ch. 24)", hp: "~600 HP", types: "Normal", strategy: "Use a Foe-Hold Orb or Blizzard/Discharge to neutralize the 4 Hitmonlee and 4 Bronzong before focusing down Regigigas with Fighting moves.", moveset: "Crush Grip, Confuse Ray, Revenge, Zen Headbutt", relatedLinks: ["Regigigas", "Aegis Cave"])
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
}

// Reusable Hyperlink Chip Bar for Navigating Between Wiki Articles
struct WikiCrossLinksSection: View {
    let links: [String]
    let onNavigate: (WikiArticleTarget) -> Void
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        let resolved = links.compactMap { name -> (String, WikiArticleTarget)? in
            guard let target = PMDWikiDatabase.resolveArticle(named: name) else { return nil }
            return (name, target)
        }
        if !resolved.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Label("Related Wiki Articles", systemImage: "link")
                    .font(.headline)
                    .foregroundColor(t.gold)

                FlowLayoutLinks(items: resolved) { name, target in
                    Button {
                        onNavigate(target)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.right.square.fill")
                                .font(.caption2)
                            Text(name)
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(t.accent.opacity(0.2))
                        .foregroundColor(t.accent)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(t.accent.opacity(0.6), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pmdCard()
        }
    }
}

struct FlowLayoutLinks<Data: RandomAccessCollection, Content: View>: View where Data.Element == (String, WikiArticleTarget) {
    let items: Data
    let content: (String, WikiArticleTarget) -> Content

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(Array(items), id: \.0) { name, target in
                content(name, target)
            }
        }
    }
}

struct PMDWikiView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    @State private var selectedCategory: WikiCategory = .story
    @State private var searchText: String = ""
    @State private var pokedexFilter: PokedexFilter = .all
    @State private var isGridView: Bool = true
    @State private var navPath: [WikiArticleTarget] = []
    @AppStorage("pmdRoadmapCompleted") private var completedStepsRaw: String = ""

    private var completedSteps: Set<String> {
        Set(completedStepsRaw.split(separator: ",").map(String.init))
    }

    private func toggleStep(_ id: String) {
        var set = completedSteps
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        completedStepsRaw = set.joined(separator: ",")
    }

    var body: some View {
        let t = themeMgr.current
        NavigationStack(path: $navPath) {
            VStack(spacing: 10) {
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
                                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(t.gold.opacity(0.7), lineWidth: 1.2))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 8)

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
                    if selectedCategory == .pokedex {
                        Button {
                            withAnimation { isGridView.toggle() }
                        } label: {
                            Image(systemName: isGridView ? "list.bullet" : "square.grid.3x3.fill")
                                .foregroundColor(t.gold)
                        }
                    }
                }
                .padding(10)
                .background(t.cardBackground)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder.opacity(0.6), lineWidth: 1))
                .padding(.horizontal)

                if selectedCategory == .pokedex {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(PokedexFilter.allCases) { f in
                                Button {
                                    pokedexFilter = f
                                } label: {
                                    Text(f.rawValue)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(pokedexFilter == f ? t.gold : t.cardBackground)
                                        .foregroundColor(pokedexFilter == f ? .black : t.primaryText)
                                        .cornerRadius(12)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        switch selectedCategory {
                        case .story:
                            ForEach(["Main Story", "Post-Game Story"], id: \.self) { actName in
                                Text(actName == "Main Story" ? "Main Story (Chapters 1–20)" : "Post-Game Story (Chapters 21–28)")
                                    .font(.headline)
                                    .foregroundColor(t.gold)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.top, 4)

                                ForEach(filteredChapters.filter { $0.act == actName }) { ch in
                                    HStack(spacing: 12) {
                                        Button {
                                            toggleStep("ch_\(ch.id)")
                                        } label: {
                                            Image(systemName: completedSteps.contains("ch_\(ch.id)") ? "checkmark.circle.fill" : "circle")
                                                .font(.title3)
                                                .foregroundColor(completedSteps.contains("ch_\(ch.id)") ? .green : t.gold)
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            navPath.append(.chapter(ch))
                                        } label: {
                                            HStack(spacing: 10) {
                                                CachedPokemonPortrait(dexID: ch.bossDexID, fallbackSymbol: "book.fill", size: 48)
                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text("\(ch.chapter): \(ch.title)")
                                                        .font(.subheadline.bold())
                                                        .strikethrough(completedSteps.contains("ch_\(ch.id)"))
                                                        .multilineTextAlignment(.leading)
                                                    Text(ch.dungeon)
                                                        .font(.caption2.bold())
                                                        .foregroundColor(t.gold)
                                                    Text(ch.summary)
                                                        .font(.caption2)
                                                        .foregroundColor(t.secondaryText)
                                                        .lineLimit(2)
                                                        .multilineTextAlignment(.leading)
                                                }
                                                Spacer()
                                                Image(systemName: "chevron.right")
                                                    .font(.caption.bold())
                                                    .foregroundColor(t.accent)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .pmdCard()
                                }
                            }

                        case .pokedex:
                            if isGridView {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                    ForEach(filteredPokedex) { p in
                                        Button {
                                            navPath.append(.pokemon(p))
                                        } label: {
                                            VStack(spacing: 5) {
                                                CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 64)
                                                Text(String(format: "#%03d", p.id))
                                                    .font(.caption2.monospacedDigit())
                                                    .foregroundColor(t.gold)
                                                Text(p.name)
                                                    .font(.caption.bold())
                                                    .lineLimit(1)
                                                Text("IQ \(p.iqGroup)")
                                                    .font(.system(size: 10, weight: .bold))
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(t.accent.opacity(0.2))
                                                    .foregroundColor(t.accent)
                                                    .cornerRadius(4)
                                            }
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .padding(.horizontal, 6)
                                            .background(t.cardBackground)
                                            .cornerRadius(12)
                                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.gold.opacity(0.45), lineWidth: 1.2))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            } else {
                                ForEach(filteredPokedex) { p in
                                    Button {
                                        navPath.append(.pokemon(p))
                                    } label: {
                                        HStack(spacing: 12) {
                                            CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 54)
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Text(String(format: "#%03d %@", p.id, p.name))
                                                        .font(.headline)
                                                    Spacer()
                                                    Text("IQ \(p.iqGroup)")
                                                        .font(.caption2.bold())
                                                        .padding(.horizontal, 7)
                                                        .padding(.vertical, 3)
                                                        .background(t.gold.opacity(0.22))
                                                        .foregroundColor(t.gold)
                                                        .cornerRadius(6)
                                                }
                                                Text(p.types.joined(separator: " / "))
                                                    .font(.caption.bold())
                                                    .foregroundColor(t.accent)
                                            }
                                            Image(systemName: "chevron.right")
                                                .font(.caption)
                                                .foregroundColor(t.accent)
                                        }
                                        .pmdCard()
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                        case .items:
                            ForEach(filteredItems) { item in
                                Button {
                                    navPath.append(.item(item))
                                } label: {
                                    HStack(spacing: 12) {
                                        CachedItemSpriteView(spriteKey: item.spriteKey, tintColor: t.gold, size: 50)
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Text(item.name)
                                                    .font(.headline)
                                                Spacer()
                                                Text(item.buyPrice)
                                                    .font(.caption2.bold())
                                                    .foregroundColor(t.gold)
                                            }
                                            Text(item.category)
                                                .font(.caption2.bold())
                                                .foregroundColor(t.accent)
                                            Text(item.effect)
                                                .font(.caption)
                                                .lineLimit(2)
                                                .multilineTextAlignment(.leading)
                                        }
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(t.accent)
                                    }
                                    .pmdCard()
                                }
                                .buttonStyle(.plain)
                            }

                        case .dungeons:
                            Text("Major Boss Articles")
                                .font(.headline)
                                .foregroundColor(t.gold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            ForEach(filteredBosses) { b in
                                Button {
                                    navPath.append(.boss(b))
                                } label: {
                                    HStack(spacing: 12) {
                                        CachedPokemonPortrait(dexID: b.id, fallbackSymbol: "flame.fill", size: 56)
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
                                        }
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(t.accent)
                                    }
                                    .pmdCard()
                                }
                                .buttonStyle(.plain)
                            }

                            Text("Dungeon Articles")
                                .font(.headline)
                                .foregroundColor(t.gold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 4)
                            ForEach(filteredDungeons) { d in
                                Button {
                                    navPath.append(.dungeon(d))
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(d.name)
                                                .font(.headline)
                                            Text("\(d.arc) • \(d.floors)")
                                                .font(.caption.bold())
                                                .foregroundColor(t.accent)
                                            Text("Boss: \(d.boss)")
                                                .font(.caption2)
                                                .foregroundColor(t.secondaryText)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(t.accent)
                                    }
                                    .pmdCard()
                                }
                                .buttonStyle(.plain)
                            }

                        case .episodes:
                            ForEach(PMDWikiDatabase.specialEpisodes) { ep in
                                Button {
                                    navPath.append(.episode(ep))
                                } label: {
                                    HStack(spacing: 12) {
                                        CachedPokemonPortrait(dexID: ep.protagonistDexID, fallbackSymbol: "film.fill", size: 58)
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(ep.number)
                                                .font(.caption2.bold())
                                                .foregroundColor(t.gold)
                                            Text(ep.title)
                                                .font(.headline)
                                            Text("Play as: \(ep.protagonist)")
                                                .font(.caption.bold())
                                                .foregroundColor(t.accent)
                                            Text(ep.unlockRequirement)
                                                .font(.caption2)
                                                .foregroundColor(t.secondaryText)
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(t.accent)
                                    }
                                    .pmdCard()
                                }
                                .buttonStyle(.plain)
                            }

                        case .mechanics:
                            FullPersonalityQuizView()

                            Text("Luminous Spring Special Evolutions")
                                .font(.headline)
                                .foregroundColor(t.gold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            ForEach(PMDExtraData.evolutions) { evo in
                                HStack(spacing: 10) {
                                    CachedPokemonPortrait(dexID: evo.id, fallbackSymbol: "sparkles", size: 46)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("\(evo.baseName) → \(evo.evolvedName)")
                                            .font(.subheadline.bold())
                                        Text(evo.requirement)
                                            .font(.caption2)
                                            .foregroundColor(t.accent)
                                    }
                                    Spacer()
                                }
                                .pmdCard()
                            }

                            Text("IQ Groups (A–H)")
                                .font(.headline)
                                .foregroundColor(t.gold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            ForEach(PMDWikiDatabase.iqGroups) { g in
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
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .navigationDestination(for: WikiArticleTarget.self) { target in
                WikiArticleDetailView(target: target) { nextTarget in
                    navPath.append(nextTarget)
                }
            }
        }
    }

    private var filteredChapters: [StoryChapterGuide] {
        searchText.isEmpty ? PMDExtraData.fullWalkthrough : PMDExtraData.fullWalkthrough.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) || $0.dungeon.localizedCaseInsensitiveContains(searchText) || $0.bossName.localizedCaseInsensitiveContains(searchText) || $0.walkthroughBody.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredPokedex: [BundledPokemonEntry] {
        var base = PMDWikiDatabase.pokedex
        switch pokedexFilter {
        case .all: break
        case .starters: base = base.filter { PMDWikiDatabase.starterIDs.contains($0.id) }
        case .legends: base = base.filter { PMDWikiDatabase.legendIDs.contains($0.id) }
        case .secretSlab: base = base.filter { PMDWikiDatabase.secretSlabIDs.contains($0.id) }
        }
        guard !searchText.isEmpty else { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            String($0.id) == searchText ||
            $0.types.joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredItems: [WikiItemEntry] {
        searchText.isEmpty ? PMDWikiDatabase.items : PMDWikiDatabase.items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.fullArticle.localizedCaseInsensitiveContains(searchText) || $0.category.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredDungeons: [WikiDungeonEntry] {
        searchText.isEmpty ? PMDWikiDatabase.dungeons : PMDWikiDatabase.dungeons.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.boss.localizedCaseInsensitiveContains(searchText) || $0.overview.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredBosses: [WikiBossEntry] {
        searchText.isEmpty ? PMDWikiDatabase.bosses : PMDWikiDatabase.bosses.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.location.localizedCaseInsensitiveContains(searchText) || $0.strategy.localizedCaseInsensitiveContains(searchText)
        }
    }
}

// ==========================================
// Full Formatted Hyperlinked Wiki Article Page
// ==========================================
struct WikiArticleDetailView: View {
    let target: WikiArticleTarget
    let onNavigate: (WikiArticleTarget) -> Void

    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                switch target {
                case .chapter(let ch):
                    HStack(spacing: 14) {
                        CachedPokemonPortrait(dexID: ch.bossDexID, fallbackSymbol: "book.fill", size: 74)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(ch.act) • \(ch.chapter)")
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                            Text(ch.title)
                                .font(.title2.bold())
                            Text(ch.dungeon)
                                .font(.caption.bold())
                                .foregroundColor(t.accent)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    articleSection(title: "Chapter Walkthrough", icon: "text.book.closed.fill", bodyText: ch.walkthroughBody, accent: t.gold)
                    articleSection(title: "Boss & Dungeon Strategy (\(ch.bossName))", icon: "flame.fill", bodyText: ch.bossTactics, accent: t.accent)
                    WikiCrossLinksSection(links: ch.relatedArticles, onNavigate: onNavigate)

                case .episode(let ep):
                    HStack(spacing: 14) {
                        CachedPokemonPortrait(dexID: ep.protagonistDexID, fallbackSymbol: "film.fill", size: 76)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ep.number)
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                            Text(ep.title)
                                .font(.title2.bold())
                            Text("Protagonist: \(ep.protagonist)")
                                .font(.caption.bold())
                                .foregroundColor(t.accent)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    articleSection(title: "How to Unlock", icon: "lock.open.fill", bodyText: ep.unlockRequirement, accent: t.gold)
                    articleSection(title: "Dungeons Traversed", icon: "map.fill", bodyText: ep.dungeons, accent: t.accent)
                    articleSection(title: "Story & Lore Summary", icon: "sparkles", bodyText: ep.storySummary, accent: t.gold)
                    articleSection(title: "Walkthrough & Boss Tips", icon: "shield.fill", bodyText: ep.keyTips, accent: t.accent)
                    articleSection(title: "Completion Rewards", icon: "gift.fill", bodyText: ep.rewards, accent: t.gold)
                    WikiCrossLinksSection(links: ep.relatedLinks, onNavigate: onNavigate)

                case .item(let item):
                    HStack(spacing: 16) {
                        CachedItemSpriteView(spriteKey: item.spriteKey, tintColor: t.gold, size: 72)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.category.uppercased())
                                .font(.caption2.bold())
                                .foregroundColor(t.gold)
                            Text(item.name)
                                .font(.title2.bold())
                            Text("Kecleon Buy Price: \(item.buyPrice)")
                                .font(.caption.bold())
                                .foregroundColor(t.accent)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    articleSection(title: "In-Depth Item Mechanics", icon: "bag.fill", bodyText: item.fullArticle, accent: t.gold)
                    articleSection(title: "Where to Find / Farm", icon: "mappin.and.ellipse", bodyText: item.howToGet, accent: t.accent)
                    WikiCrossLinksSection(links: item.relatedLinks, onNavigate: onNavigate)

                case .dungeon(let d):
                    VStack(alignment: .leading, spacing: 6) {
                        Text(d.arc)
                            .font(.caption.bold())
                            .foregroundColor(t.gold)
                        Text(d.name)
                            .font(.title2.bold())
                        HStack {
                            Label(d.floors, systemImage: "stairs")
                            Spacer()
                            Label(d.rules, systemImage: "exclamationmark.shield.fill")
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.accent)
                    }
                    .pmdCard()

                    articleSection(title: "Dungeon Overview", icon: "map.fill", bodyText: d.overview, accent: t.gold)
                    articleSection(title: "Boss & Key Loot (\(d.boss))", icon: "sparkles", bodyText: "Key Loot: \(d.keyLoot)\n\nField Strategy: \(d.tips)", accent: t.accent)
                    WikiCrossLinksSection(links: d.relatedLinks, onNavigate: onNavigate)

                case .boss(let b):
                    HStack(spacing: 16) {
                        CachedPokemonPortrait(dexID: b.id, fallbackSymbol: "flame.fill", size: 78)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(b.location)
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                            Text(b.name)
                                .font(.title2.bold())
                            Text("\(b.types) • \(b.hp)")
                                .font(.caption.bold())
                                .foregroundColor(t.accent)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    articleSection(title: "Signature Moveset", icon: "bolt.fill", bodyText: b.moveset, accent: t.gold)
                    articleSection(title: "Winning Boss Strategy", icon: "shield.lefthalf.filled", bodyText: b.strategy, accent: t.accent)
                    WikiCrossLinksSection(links: b.relatedLinks, onNavigate: onNavigate)

                case .pokemon(let p):
                    HStack(spacing: 16) {
                        CachedPokemonPortrait(dexID: p.id, emotion: "Normal", fallbackSymbol: "sparkles", size: 82)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(String(format: "#%03d %@", p.id, p.name))
                                .font(.title2.bold())
                            Text(p.types.joined(separator: " / "))
                                .font(.subheadline.bold())
                                .foregroundColor(t.accent)
                            Text("IQ Group \(p.iqGroup) • Base Recruit: \(String(format: "%.1f%%", p.baseRecruitRate))")
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Dialogue Portraits")
                            .font(.headline)
                            .foregroundColor(t.accent)
                        HStack(spacing: 10) {
                            ForEach(["Normal", "Happy", "Determined", "Surprised", "Pain"], id: \.self) { emo in
                                VStack(spacing: 4) {
                                    CachedPokemonPortrait(dexID: p.id, emotion: emo, fallbackSymbol: "face.smiling", size: 48)
                                    Text(emo)
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(t.secondaryText)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pmdCard()

                    articleSection(title: "Recruitment & Spawn Guide", icon: "person.badge.plus", bodyText: p.recruitNote, accent: t.gold)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Base Stats Breakdown")
                            .font(.headline)
                            .foregroundColor(t.accent)
                        statBar(label: "HP", value: p.hp, tint: .green)
                        statBar(label: "Attack", value: p.atk, tint: .orange)
                        statBar(label: "Defense", value: p.def, tint: .blue)
                        statBar(label: "Sp. Atk", value: p.spAtk, tint: .purple)
                        statBar(label: "Sp. Def", value: p.spDef, tint: .teal)
                        statBar(label: "Speed", value: p.spd, tint: .yellow)
                    }
                    .pmdCard()
                    .task {
                        await syncMgr.fetchEmotionPortraits(for: p.id)
                    }
                }
            }
            .padding()
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle(articleTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var articleTitle: String {
        switch target {
        case .pokemon(let p): return p.name
        case .item(let i):    return i.name
        case .chapter(let c): return c.chapter
        case .dungeon(let d): return d.name
        case .boss(let b):    return b.name
        case .episode(let e): return e.number
        }
    }

    private func articleSection(title: String, icon: String, bodyText: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(accent)
            Text(bodyText)
                .font(.subheadline)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pmdCard()
    }

    private func statBar(label: String, value: Int, tint: Color) -> some View {
        HStack {
            Text(label)
                .font(.caption.bold())
                .frame(width: 64, alignment: .leading)
            ProgressView(value: Double(min(value, 180)), total: 180.0)
                .tint(tint)
            Text("\(value)")
                .font(.caption.monospacedDigit().bold())
                .frame(width: 34, alignment: .trailing)
        }
    }
}
