import SwiftUI

enum WikiCategory: String, CaseIterable, Identifiable {
    case pokedex     = "Pokédex"
    case dungeons    = "Dungeons"
    case bosses      = "Boss Guides"
    case items       = "Items & Sprites"
    case story       = "Walkthrough"
    case episodes    = "Special Episodes"
    case iq          = "IQ & Skills"
    case hazards     = "Traps & Hazards"
    case legendaries = "Legendaries & Ranks"
    case mechanics   = "Mechanics & Quiz"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .pokedex:     return "square.grid.2x2.fill"
        case .dungeons:    return "map.fill"
        case .bosses:      return "flame.fill"
        case .items:       return "bag.fill"
        case .story:       return "book.pages.fill"
        case .episodes:    return "film.stack.fill"
        case .iq:          return "brain.head.profile"
        case .hazards:     return "exclamationmark.triangle.fill"
        case .legendaries: return "crown.fill"
        case .mechanics:   return "sparkles"
        }
    }

    var subtitle: String {
        switch self {
        case .pokedex:     return "493 Pokémon, portraits & floors"
        case .dungeons:    return "80+ dungeons & wild encounters"
        case .bosses:      return "26 story & legendary bosses"
        case .items:       return "Core items & imported sprites"
        case .story:       return "Chapters 1–28 checklist & tips"
        case .episodes:    return "All 5 Sky side stories"
        case .iq:          return "Groups A–J & 32 IQ skills"
        case .hazards:     return "Traps, weather & status cures"
        case .legendaries: return "7 Treasures, Slab & Ranks"
        case .mechanics:   return "Spinda, Swaps, Evo & Quiz"
        }
    }

    var tint: Color {
        switch self {
        case .pokedex:     return .cyan
        case .dungeons:    return .teal
        case .bosses:      return .orange
        case .items:       return Color(red: 1.0, green: 0.84, blue: 0.35)
        case .story:       return .blue
        case .episodes:    return .purple
        case .iq:          return .pink
        case .hazards:     return .red
        case .legendaries: return .yellow
        case .mechanics:   return .green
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

enum ItemCategoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case seedsBerries = "Seeds & Berries"
    case foodGummis = "Food & Gummis"
    case orbs = "Orbs"
    case heldGear = "Held Gear"
    case tms = "TMs & HMs"
    case exclusive = "Exclusive"
    case special = "Boxes & Other"

    var id: String { rawValue }

    func matches(_ item: WikiItemEntry) -> Bool {
        if self == .all { return true }
        let c = item.category.lowercased()
        switch self {
        case .all:
            return true
        case .seedsBerries:
            return c.contains("seed") || c.contains("berr") || c.contains("vitamin")
        case .foodGummis:
            return c.contains("food") || c.contains("gummi") || c.contains("drink")
        case .orbs:
            return c.contains("orb")
        case .heldGear:
            return c.contains("held") || c.contains("recruit")
        case .tms:
            return c.contains("tm") || c.contains("hm")
        case .exclusive:
            return c.contains("exclusive")
        case .special:
            return c.contains("box") || c.contains("throw") || c.contains("other") || c.contains("special") || c.contains("legend") || c.contains("money") || c.contains("link")
        }
    }
}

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
            storySummary: "Set before your hero arrives in Treasure Town, Bidoof joins Wigglytuff's Guild as a clumsy rookie. Duped by Snover, Bidoof discovers the legendary Star Cave where Jirachi slumbers—and instead of wishing for power, wishes for new friends to join the Guild.",
            keyTips: "Bidoof starts at Lv. 14 with Rollout and Defense Curl. Save Oran Berries and Reviver Seeds for the Jirachi boss battle at Star Cave Pit.",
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
            storySummary: "After dragging Dusknoir back into the future, Grovyle discovers the planet is still paralyzed. Forming an uneasy alliance with Dusknoir, they climb Vast Ice Mountain to confront Primal Dialga—until Arceus spares the future timeline as a reward for saving the past!",
            keyTips: "Grovyle and Dusknoir start around Lv. 42–45. Link Dusknoir's Shadow Punch + Ice Punch and save Reviver Seeds for Primal Dialga at Vast Ice Mountain Pinnacle.",
            rewards: "Completes the canon story of Grovyle, Dusknoir, and Shiny Celebi.",
            relatedLinks: ["Grovyle", "Dusknoir", "Celebi", "Primal Dialga"]
        )
    ]

    struct FloorList: Decodable {
        let file: String
        let rows: [[String]]
    }

    static let encounters: [String: FloorList] = {
        guard let file = Bundle.main.url(forResource: "sky_encounters", withExtension: "json"),
              let data = try? Data(contentsOf: file),
              let result = try? JSONDecoder().decode([String: FloorList].self, from: data) else { return [:] }
        return result
    }()

    static func locations(_ species: String) -> [String] {
        encounters.flatMap { name, list in
            list.rows.compactMap { row -> String? in
                guard row[0].split(separator: "(").first.map({ String($0).trimmingCharacters(in: .whitespaces) }) == species else { return nil }
                return "\(name) • \(row[1])"
            }
        }.sorted()
    }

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
        WikiItemEntry(id: "i16", name: "Gracidea", spriteKey: "gracidea", category: "Special", buyPrice: "Key Item", effect: "Transforms Shaymin into Sky Forme inside dungeons (Grass/Flying with Serene Grace).", fullArticle: "Obtained after completing the Sky Peak expedition in the post-game. Using the Gracidea inside a dungeon transforms Shaymin into Sky Forme for the rest of the dungeon, boosting its Speed and granting Serene Grace.", howToGet: "Sky Peak Summit / Shaymin Village", relatedLinks: ["Shaymin", "Sky Peak"]),
        WikiItemEntry(id: "field0", name: "Apple", spriteKey: "Apple", category: "Food", buyPrice: "", effect: "Restores 50 Belly.", fullArticle: "Restores 50 Belly. Eat when at least 50 points are missing. At full Belly it raises the temporary maximum instead.", howToGet: "", relatedLinks: ["Big Apple"]),
        WikiItemEntry(id: "field1", name: "Big Apple", spriteKey: "Apple", category: "Food", buyPrice: "", effect: "Restores 100 Belly.", fullArticle: "Restores 100 Belly. Save these for long routes. One slot can replace two ordinary Apples when you wait until nearly empty.", howToGet: "", relatedLinks: ["Apple"]),
        WikiItemEntry(id: "field2", name: "Huge Apple", spriteKey: "Apple", category: "Food", buyPrice: "", effect: "Fills Belly and increases its maximum.", fullArticle: "Fills Belly and increases its maximum. Use early in a long expedition to benefit from the larger reserve across more floors.", howToGet: "", relatedLinks: ["Big Apple"]),
        WikiItemEntry(id: "field3", name: "Max Elixir", spriteKey: "Medicine", category: "Drinks", buyPrice: "", effect: "Restores PP for all moves.", fullArticle: "Restores PP for all moves. Rotate attacks before drinking so that several moves benefit. Keep one in reserve for the boss.", howToGet: "", relatedLinks: ["Ginseng"]),
        WikiItemEntry(id: "field4", name: "Ginseng", spriteKey: "Medicine", category: "Drinks", buyPrice: "", effect: "Strengthens the selected set move.", fullArticle: "Strengthens the selected set move. Set the move you want to improve before drinking. Choose an attack you use frequently.", howToGet: "", relatedLinks: ["Max Elixir"]),
        WikiItemEntry(id: "field5", name: "Pecha Berry", spriteKey: "Pecha", category: "Berries", buyPrice: "", effect: "Cures poisoning.", fullArticle: "Cures poisoning. If stairs are next to you, change floors to save the berry. Otherwise cure poison before a long corridor.", howToGet: "", relatedLinks: ["Oran Berry"]),
        WikiItemEntry(id: "field6", name: "Cheri Berry", spriteKey: "Cheri", category: "Berries", buyPrice: "", effect: "Relieves paralysis.", fullArticle: "Relieves paralysis. Keep this for floors with opponents that can repeatedly paralyse your leader.", howToGet: "", relatedLinks: ["Heal Seed"]),
        WikiItemEntry(id: "field7", name: "Chesto Berry", spriteKey: "Chesto", category: "Berries", buyPrice: "", effect: "Prevents sleep for a time.", fullArticle: "Prevents sleep for a time. Eat before entering a room with sleep users. A sleeping leader cannot choose an item.", howToGet: "", relatedLinks: ["Heal Seed"]),
        WikiItemEntry(id: "field8", name: "Sitrus Berry", spriteKey: "Sitrus", category: "Berries", buyPrice: "", effect: "Restores HP or increases maximum HP at full health.", fullArticle: "Restores HP or increases maximum HP at full health. For a lasting stat increase, wait until the intended teammate has full HP.", howToGet: "", relatedLinks: ["Oran Berry"]),
        WikiItemEntry(id: "field9", name: "Heal Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Clears negative status conditions.", fullArticle: "Clears negative status conditions. Give it to the affected teammate instead of automatically eating it with the leader.", howToGet: "", relatedLinks: ["Pecha Berry"]),
        WikiItemEntry(id: "field10", name: "Warp Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Warps the recipient elsewhere on the floor.", fullArticle: "Warps the recipient elsewhere on the floor. Throw at a dangerous enemy to open a corridor. Eating it yourself can separate you from the team.", howToGet: "", relatedLinks: ["Pure Seed"]),
        WikiItemEntry(id: "field11", name: "Stun Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Petrifies the target until disturbed.", fullArticle: "Petrifies the target until disturbed. Stop a pursuer, then move away. Avoid attacks that would free it.", howToGet: "", relatedLinks: ["Warp Seed"]),
        WikiItemEntry(id: "field12", name: "Quick Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Raises movement speed temporarily.", fullArticle: "Raises movement speed temporarily. Use the extra actions to reposition or heal before committing to another attack.", howToGet: "", relatedLinks: ["Violent Seed"]),
        WikiItemEntry(id: "field13", name: "Blast Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Deals fixed damage.", fullArticle: "Deals fixed damage. Face the intended adjacent target before eating. Throwing is useful at range but can miss.", howToGet: "", relatedLinks: ["Stun Seed"]),
        WikiItemEntry(id: "field14", name: "Life Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Raises maximum HP.", fullArticle: "Raises maximum HP. Allocate it to a fragile teammate who routinely falls just short of surviving a hit.", howToGet: "", relatedLinks: ["Sitrus Berry"]),
        WikiItemEntry(id: "field15", name: "Eyedrop Seed", spriteKey: "Seeds", category: "Seeds", buyPrice: "", effect: "Reveals hidden traps on the current floor.", fullArticle: "Reveals hidden traps on the current floor. Use before exploring a dense floor rather than just before taking the stairs.", howToGet: "", relatedLinks: ["Goggle Specs"]),
        WikiItemEntry(id: "field16", name: "X-Ray Specs", spriteKey: "Scopes", category: "Held gear", buyPrice: "", effect: "Shows enemies and items on the map.", fullArticle: "Shows enemies and items on the map. Watch moving markers before entering rooms. Concentrated markers can warn of a Monster House.", howToGet: "", relatedLinks: ["Goggle Specs"]),
        WikiItemEntry(id: "field17", name: "Goggle Specs", spriteKey: "Scopes", category: "Held gear", buyPrice: "", effect: "Reveals hidden traps.", fullArticle: "Reveals hidden traps. Put these on before crossing a suspicious room. Check the spelling against the lookalike Google Specs.", howToGet: "", relatedLinks: ["X-Ray Specs"]),
        WikiItemEntry(id: "field18", name: "Pass Scarf", spriteKey: "Garments", category: "Held gear", buyPrice: "", effect: "Redirects attacks at the cost of Belly.", fullArticle: "Redirects attacks at the cost of Belly. Check who is standing next to you. Redirecting damage can endanger an ally.", howToGet: "", relatedLinks: ["Apple"]),
        WikiItemEntry(id: "field19", name: "Mobile Scarf", spriteKey: "Garments", category: "Held gear", buyPrice: "", effect: "Allows travel through walls at a Belly cost.", fullArticle: "Allows travel through walls at a Belly cost. Use short wall crossings to escape corridors and keep food available for the return.", howToGet: "", relatedLinks: ["Big Apple"]),
        WikiItemEntry(id: "field20", name: "Amber Tear", spriteKey: "AmberTear", category: "Recruit gear", buyPrice: "", effect: "Improves recruitment chances.", fullArticle: "Improves recruitment chances. Equip on the leader before delivering the final hit. Leave room for a new teammate.", howToGet: "", relatedLinks: ["Friend Bow"]),
        WikiItemEntry(id: "field21", name: "Mystery Part", spriteKey: "EnigmaPart", category: "Special", buyPrice: "", effect: "Enables certain legendary encounters.", fullArticle: "Enables certain legendary encounters. Carry it into the relevant dungeon. A copy left in storage will not trigger the encounter.", howToGet: "", relatedLinks: ["Secret Slab & Mystery Part"]),
        WikiItemEntry(id: "field22", name: "Escape Orb", spriteKey: "Orb", category: "Orbs", buyPrice: "", effect: "Leaves the dungeon with your supplies.", fullArticle: "Leaves the dungeon with your supplies. Use before a losing fight on an ordinary floor. Orbs can be blocked during boss encounters.", howToGet: "", relatedLinks: ["Reviver Seed"]),
        WikiItemEntry(id: "field23", name: "Luminous Orb", spriteKey: "Orb", category: "Orbs", buyPrice: "", effect: "Reveals the floor layout.", fullArticle: "Reveals the floor layout. Use at the start of a floor to plan a direct route and conserve Belly.", howToGet: "", relatedLinks: ["X-Ray Specs"]),
        WikiItemEntry(id: "field24", name: "Cleanse Orb", spriteKey: "Orb", category: "Orbs", buyPrice: "", effect: "Removes sticky status from items.", fullArticle: "Removes sticky status from items. Check the bag after a Sticky Trap and before an important fight.", howToGet: "", relatedLinks: ["Reviver Seed"]),
        WikiItemEntry(id: "field25", name: "Key", spriteKey: "Key", category: "Special", buyPrice: "", effect: "Opens locked chambers.", fullArticle: "Opens locked chambers. Bring a spare when hunting locked treasure. Stand facing the locked door to use it.", howToGet: "", relatedLinks: ["Escape Orb"])
    ]

    private static let guides: [WikiDungeonEntry] = [
        WikiDungeonEntry(id: "d1", name: "Beach Cave", arc: "Main Story (Ch. 1)", floors: "B1F–B4F + Pit", rules: "Standard", boss: "Koffing & Zubat", keyLoot: "Relic Fragment, Oran Berries", tips: "Your very first dungeon. Great for quick 1-floor Wonder Mail S farming missions!", overview: "A seaside cavern just below Treasure Town where Koffing and Zubat hide after stealing your partner's Relic Fragment.", relatedLinks: ["Oran Berry", "Koffing", "Zubat"]),
        WikiDungeonEntry(id: "d8", name: "Mt. Bristle", arc: "Main Story (Ch. 3)", floors: "1F–9F + Peak", rules: "Standard", boss: "Drowzee", keyLoot: "Sleep Seeds, Oran Berries, Gravelerocks", tips: "Machop and Geodude hit hard early—keep Oran Berries ready and throw a Sleep Seed at Drowzee on Turn 1.", overview: "A steep rocky peak overlooking Treasure Town where the outlaw Drowzee lures Azurill in search of hidden treasure.", relatedLinks: ["Drowzee", "Sleep Seed & X-Eye Seed", "Oran Berry"]),
        WikiDungeonEntry(id: "d9", name: "Steam Cave", arc: "Main Story (Ch. 9)", floors: "1F–8F + Upper 7F + Peak", rules: "Midpoint Kangaskhan Rock", boss: "Groudon (Illusion)", keyLoot: "Fire/Ground Gummis, Apples, Reviver Seeds", tips: "Use Water or Grass moves if available, or shut down Groudon immediately with Sleep/X-Eye Seeds.", overview: "A misty volcanic peak hiding the Time Gear guarded by Uxie and an illusion of Groudon.", relatedLinks: ["Groudon (Illusion)", "Sleep Seed & X-Eye Seed", "Reviver Seed"]),
        WikiDungeonEntry(id: "d10", name: "Amp Plains", arc: "Main Story (Ch. 10)", floors: "1F–10F + Far 9F + Clearing", rules: "Midpoint Kangaskhan Rock", boss: "Luxray & Luxio Pack", keyLoot: "Yellow Gummis, Cheri Berries, Sleep Seeds", tips: "Bring Cheri Berries for paralysis and a room-wide move or Foe-Hold/Totter Orb for the 9-member Luxray pack.", overview: "A thunderstorm-swept plateau packed with Electric-types and Manectric/Luxray packs.", relatedLinks: ["Luxray & Luxio Pack", "Cheri Berry", "Foe-Hold & Cleanse Orbs"]),
        WikiDungeonEntry(id: "d11", name: "Crystal Crossing", arc: "Main Story (Ch. 12)", floors: "B1F–B13F + Lake", rules: "Standard", boss: "Grovyle", keyLoot: "Sky/Silver Gummis, Heal Seeds, Max Elixirs", tips: "Watch out for Glalie and Floatzel on deep floors; Grovyle hits fast with Leaf Blade and Dig—status seeds shut him down.", overview: "A luminous crystal cavern leading to Crystal Lake where you confront Grovyle alongside Dusknoir.", relatedLinks: ["Grovyle", "Max Elixir", "Sleep Seed & X-Eye Seed"]),
        WikiDungeonEntry(id: "d12", name: "Brine Cave", arc: "Main Story (Ch. 17)", floors: "B1F–B9F + Lower B5F + Pit", rules: "Chatot Guest (Must Survive)", boss: "Kabutops & Omastar", keyLoot: "Blue Gummis, Oran Berries, Reviver Seeds", tips: "Chatot is a mandatory escort—pack Reviver Seeds and neutralize the Omastar duo quickly before they spam Leer + Water Gun.", overview: "A tide-carved sea cavern concealing the ancient Lapras pattern that opens the way to the Hidden Land.", relatedLinks: ["Kabutops & Omastar", "Reviver Seed", "Blue Gummi"]),
        WikiDungeonEntry(id: "d2", name: "Temporal Tower", arc: "Main Story Finale (Ch. 19–20)", floors: "1F–13F + Spire 10F + Pinnacle", rules: "No SOS Rescue on 1st Clear", boss: "Primal Dialga", keyLoot: "Time Gears", tips: "Bring Pure Seeds for Temporal Spire Monster Houses and Vile/Violent/Sleep Seeds for Primal Dialga.", overview: "The crumbling tower floating above the Hidden Land that regulates the flow of time across the entire world.", relatedLinks: ["Primal Dialga", "Reviver Seed", "Pure Seed", "Vile Seed"]),
        WikiDungeonEntry(id: "d3", name: "Mystifying Forest", arc: "Post-Game (Ch. 21)", floors: "1F–13F + Clearing", rules: "Celebi spawns with Secret Slab", boss: "Guildmaster Wigglytuff & Guild", keyLoot: "Secret Rank Unlock", tips: "Bring a Foe-Hold Orb or room-clear move for the 8-member Guild battle at the clearing.", overview: "Site of Wigglytuff's Guild graduation exam—and the post-game home of Celebi (10F) when carrying a Secret Slab.", relatedLinks: ["Guildmaster Wigglytuff & Guild", "Celebi", "Secret Slab & Mystery Part"]),
        WikiDungeonEntry(id: "d4", name: "Aegis Cave", arc: "Post-Game (Ch. 24)", floors: "Ice / Rock / Steel / Pit", rules: "Unown Stone Seals", boss: "Regigigas, Hitmonlee & Bronzong", keyLoot: "Unown Stones (I, C, E, R, O, K, S, T, L)", tips: "Collect Unown Stones spelling ICE, ROCK, and STEEL to unlock each chamber.", overview: "An ancient ruin explored alongside Team Charm where Unown letter stones unlock the chambers of the legendary titans.", relatedLinks: ["Regigigas & Guardians", "Special Episode 4: Here Comes Team Charm!"]),
        WikiDungeonEntry(id: "d13", name: "Spacial Rift", arc: "Post-Game (Ch. 26)", floors: "B1F–B15F + Deep B9F + Bottom", rules: "Latias/Latios/Darkrai with Slab", boss: "Palkia", keyLoot: "Dragon/Psychic Gummis, Pure Seeds", tips: "Porygon-Z uses Discharge room-wide—watch your Water/Flying teammates! Bring Sleep/Violent Seeds for Palkia.", overview: "A warped dimension of floating islands where Palkia drags your team before revealing Darkrai's plot.", relatedLinks: ["Palkia", "Pure Seed", "Reviver Seed"]),
        WikiDungeonEntry(id: "d5", name: "Dark Crater", arc: "Post-Game Finale (Ch. 27)", floors: "B1F–B15F + Deep B14F + Pit", rules: "Cresselia Mandatory Guest", boss: "Darkrai & Rhyperior Crew", keyLoot: "Fire/Dark Gummis, Reviver Seeds", tips: "Do NOT rely on Electric moves in the boss fight—Rhyperior's LightningRod absorbs them all!", overview: "A volcanic abyss at the edge of the world where Darkrai attempts to lure your team into a dimensional trap.", relatedLinks: ["Darkrai & Minions", "Cresselia", "Reviver Seed"]),
        WikiDungeonEntry(id: "d14", name: "Marine Resort", arc: "Post-Game (Ch. 28)", floors: "1F–19F", rules: "Unlocks Hero/Partner Evolution", boss: "None", keyLoot: "All 17 Type Gummis, Wonder Gummis, Apples", tips: "Best Gummi farming dungeon in the game! Unlocking Marine Resort via Manaphy finally lets your Hero & Partner evolve at Luminous Spring.", overview: "A sunlit coastal paradise discovered by Manaphy, teeming with Gummis and friendly Water/Grass Pokémon.", relatedLinks: ["Wonder Gummi", "Blue Gummi", "Manaphy"]),
        WikiDungeonEntry(id: "d6", name: "Sky Peak", arc: "Post-Game (Ch. 28)", floors: "1st–9th Station + Summit", rules: "Checkpoint Stations", boss: "Grimer & Muk Mob", keyLoot: "Sky Gifts, Gracidea Flower", tips: "Use Sky Gifts at Shaymin Village to send thank-you packages and boost friendship.", overview: "A towering mountain trail leading to Shaymin Village and the summit where the Gracidea blooms.", relatedLinks: ["Shaymin", "Gracidea"]),
        WikiDungeonEntry(id: "d7", name: "Zero Isle North / East / West", arc: "Ultimate Challenge", floors: "40F–75F", rules: "No EXP / Lv. 1 / Item Limits", boss: "None", keyLoot: "Golden Mask (North B75F), Amber Tear (West B40F)", tips: "North allows items and levels but disables EXP; West & East reset your level to 1.", overview: "Three brutal post-game challenge dungeons guarding the best recruitment items in Explorers of Sky.", relatedLinks: ["Golden Mask / Amber Tear", "Kecleon"]),
        WikiDungeonEntry(id: "d15", name: "Destiny Tower", arc: "Sky Exclusive Challenge", floors: "1F–99F", rules: "Lv. 1, Solo, No Items, No IQ", boss: "None (Arceus Statue at 99F)", keyLoot: "Space Globe (99F)", tips: "The ultimate solo roguelike test in Explorers of Sky. Drifblim, Smoochum, Rotom, and Alakazam are top clears; grab Pass Scarf or Warp Scarf early.", overview: "A 99-floor Explorers of Sky exclusive tower where you enter solo at Level 1 with an empty bag to earn the Space Globe.", relatedLinks: ["Pass Scarf", "Warp Seed", "Reviver Seed"])
    ]

    static let dungeons: [WikiDungeonEntry] = {
        let curated = guides + PMDWikiEncyclopedia.extraDungeons
        var seen = Set(curated.map { $0.name.lowercased() })
        let atlas = encounters.keys.sorted().compactMap { name -> WikiDungeonEntry? in
            guard !seen.contains(name.lowercased()), let list = encounters[name] else { return nil }
            seen.insert(name.lowercased())
            let info = PMDGameData.dungeons.first { $0.name == name }
            return WikiDungeonEntry(id: "atlas-" + list.file, name: name, arc: "Dungeon Atlas",
                floors: info.map { "\($0.maxFloor) mission floors" } ?? "By section",
                rules: "\(list.rows.count) wild species", boss: "None", keyLoot: "Standard dungeon loot", tips: "Check floor encounters below for recruitment targets.",
                overview: list.rows.map { $0[0] }.joined(separator: ", "), relatedLinks: [])
        }
        return curated + atlas
    }()

    static let bosses: [WikiBossEntry] = [
        WikiBossEntry(id: 96, name: "Drowzee", location: "Mt. Bristle Peak (Ch. 3)", hp: "~150 HP", types: "Psychic", strategy: "Your first solo boss check. Throw a Sleep Seed or Stun Seed on Turn 1, then hit with linked moves or Gravelerocks. Keep an Oran Berry ready in case Confusion lands.", moveset: "Pound, Hypnosis, Disable, Confusion", relatedLinks: ["Mt. Bristle", "Sleep Seed & X-Eye Seed", "Oran Berry"]),
        WikiBossEntry(id: 383, name: "Groudon (Illusion)", location: "Steam Cave Peak (Ch. 9)", hp: "~450 HP", types: "Ground", strategy: "Groudon's Drought powers up Fire and weakens Water, but Grass and Ice still shred it. Throw a Sleep Seed or X-Eye Seed immediately—status seeds completely disable its heavy Scary Face + Mud Shot combo.", moveset: "Mud Shot, Scary Face, AncientPower, Slash", relatedLinks: ["Steam Cave", "Sleep Seed & X-Eye Seed", "Vile Seed"]),
        WikiBossEntry(id: 405, name: "Luxray & Luxio Pack", location: "Amp Plains Clearing (Ch. 10)", hp: "~350 HP (Luxray) + 8 Luxio", types: "Electric", strategy: "You are surrounded by 9 Electric-types in Sky! Use a Foe-Hold Orb or Totter Orb on Turn 1 if available, or throw a Sleep Seed at Luxray while clearing Luxio with Ground/room-wide moves.", moveset: "Spark, Bite, Charge, Swagger", relatedLinks: ["Amp Plains", "Foe-Hold & Cleanse Orbs", "Cheri Berry"]),
        WikiBossEntry(id: 253, name: "Grovyle", location: "Crystal Lake (Ch. 12)", hp: "~500 HP", types: "Grass", strategy: "Grovyle is fast and dodgy with Quick Attack and Dig. Wait out Dig by stepping back or using a status move, then lock him down with a Sleep/X-Eye Seed and Fire/Ice/Flying/Poison attacks.", moveset: "Leaf Blade, Quick Attack, Dig, Absorb", relatedLinks: ["Crystal Crossing", "Sleep Seed & X-Eye Seed", "Reviver Seed"]),
        WikiBossEntry(id: 141, name: "Kabutops & Omastar", location: "Brine Cave Pit (Ch. 17)", hp: "~450 HP (Kabutops) + 2 Omastar", types: "Rock / Water", strategy: "Protect Chatot! Grass and Electric moves deal 4×/2× damage here. Throw a Stun/Sleep Seed at Kabutops on Turn 1, KO both Omastar first, then finish Kabutops.", moveset: "Aqua Jet, Slash, Leer, Water Gun, AncientPower", relatedLinks: ["Brine Cave", "Reviver Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 477, name: "Dusknoir & Sableye", location: "Hidden Highland (Ch. 18)", hp: "~550 HP (Dusknoir) + 6 Sableye", types: "Ghost / Dark", strategy: "Grovyle fights beside you! Focus down the 6 Sableye (which spam Fury Swipes and Night Shade) with room moves or Totter/Foe-Hold Orbs before ganging up on Dusknoir.", moveset: "Shadow Punch, Ice Punch, Fire Punch, ThunderPunch, Confuse Ray", relatedLinks: ["Reviver Seed", "Foe-Hold & Cleanse Orbs", "Vile Seed"]),
        WikiBossEntry(id: 483, name: "Primal Dialga", location: "Temporal Pinnacle (Ch. 20)", hp: "~800 HP", types: "Steel / Dragon", strategy: "Turn 1: Throw a Vile Seed + Sleep Seed or X-Eye Seed. Turn 2: Eat a Violent Seed. Turn 3+: Unload linked Fighting/Ground moves before Dialga wakes up and uses Roar of Time.", moveset: "Roar of Time (full-room!), AncientPower, Dragon Claw, Metal Claw", relatedLinks: ["Dialga", "Vile Seed", "Violent Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 40, name: "Guildmaster Wigglytuff & Guild", location: "Mystifying Forest Clearing (Ch. 21)", hp: "~650 HP (Wigglytuff)", types: "Normal", strategy: "You are outnumbered 8-to-2. Use a Foe-Hold Orb or Totter Orb on Turn 1, then hit the whole clearing with Blizzard, Discharge, or Heat Wave.", moveset: "DoubleSlap, Hyper Voice, Sing, Defense Curl", relatedLinks: ["Wigglytuff", "Foe-Hold & Cleanse Orbs"]),
        WikiBossEntry(id: 486, name: "Regigigas & Guardians", location: "Aegis Cave Pit (Ch. 24)", hp: "~600 HP", types: "Normal", strategy: "Use a Foe-Hold Orb or Blizzard/Discharge to neutralize the 4 Hitmonlee and 4 Bronzong before focusing down Regigigas with Fighting moves.", moveset: "Crush Grip, Confuse Ray, Revenge, Zen Headbutt", relatedLinks: ["Regigigas", "Aegis Cave"]),
        WikiBossEntry(id: 484, name: "Palkia", location: "Spacial Rift Bottom (Ch. 26)", hp: "~750 HP", types: "Water / Dragon", strategy: "Palkia starts in a narrow corridor and uses Spacial Rend. Throw a Sleep Seed or use Smokescreen immediately, then boost with a Violent Seed.", moveset: "Spacial Rend, Dragon Claw, Water Pulse, AncientPower", relatedLinks: ["Palkia", "Spacial Rift", "Violent Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 491, name: "Darkrai & Minions", location: "Dark Crater Pit (Ch. 27)", hp: "~700 HP (Darkrai)", types: "Dark", strategy: "Protect Cresselia! Rhyperior's LightningRod blocks all Electric moves, so use Blizzard, Heat Wave, or Focus Blast. Throw a Sleep/X-Eye Seed at Darkrai on Turn 1.", moveset: "Dark Void (room sleep!), Dark Pulse, Ominous Wind, Double Team", relatedLinks: ["Darkrai", "Cresselia", "Rhyperior", "Reviver Seed"])
    ] + PMDWikiEncyclopedia.extraBosses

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

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 8)], alignment: .leading, spacing: 8) {
                    ForEach(resolved, id: \.0) { name, target in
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
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pmdCard()
        }
    }
}

enum WikiRoute: Hashable {
    case category(WikiCategory)
    case article(WikiArticleTarget)
}

struct PMDWikiView: View {
    @ObservedObject private var gameItems = SkyItemLibrary.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var globalQuery: String = ""
    @State private var navPath: [WikiRoute] = []

    private var trimmedQuery: String {
        globalQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        let t = themeMgr.current
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    // Encyclopedia Header & Global Search
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "book.closed.fill")
                                .font(.title2)
                                .foregroundColor(t.gold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Sky Encyclopedia")
                                    .font(.title3.bold())
                                    .foregroundColor(t.gold)
                                Text("100% offline Explorers of Sky reference")
                                    .font(.caption)
                                    .foregroundColor(t.secondaryText)
                            }
                            Spacer()
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(t.gold)
                            TextField("Search Pokémon, items, dungeons, bosses, traps, IQ...", text: $globalQuery)
                                .foregroundColor(t.primaryText)
                            if !globalQuery.isEmpty {
                                Button { globalQuery = "" } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(t.secondaryText)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(11)
                        .background(t.panelSurface.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder.opacity(0.5), lineWidth: 1))
                    }
                    .pmdCard()

                    if !trimmedQuery.isEmpty {
                        globalSearchResults(t: t, query: trimmedQuery)
                    } else {
                        // Spacious 2-Column Category Hub (Zero horizontal scrolling pills!)
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                            ForEach(WikiCategory.allCases) { cat in
                                Button {
                                    navPath.append(.category(cat))
                                } label: {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(cat.tint.opacity(0.2))
                                                    .frame(width: 36, height: 36)
                                                Image(systemName: cat.icon)
                                                    .font(.system(size: 16, weight: .bold))
                                                    .foregroundColor(cat.tint)
                                            }
                                            Spacer()
                                            Text(categoryCountBadge(cat))
                                                .font(.system(size: 10, weight: .heavy).monospacedDigit())
                                                .foregroundColor(t.gold)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 3)
                                                .background(t.innerBezel.opacity(0.75), in: Capsule())
                                        }
                                        Text(cat.rawValue)
                                            .font(.subheadline.bold())
                                            .foregroundColor(t.primaryText)
                                            .lineLimit(1)
                                        Text(cat.subtitle)
                                            .font(.caption2)
                                            .foregroundColor(t.secondaryText)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
                                    .pmdCard()
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .background(PMDAtmosphericBackground())
            .navigationBarHidden(true)
            .navigationDestination(for: WikiRoute.self) { route in
                switch route {
                case .category(let cat):
                    WikiCategoryDetailScreen(category: cat) { target in
                        navPath.append(.article(target))
                    }
                case .article(let target):
                    WikiArticleDetailView(target: target) { nextTarget in
                        navPath.append(.article(nextTarget))
                    }
                }
            }
        }
    }

    private func categoryCountBadge(_ cat: WikiCategory) -> String {
        switch cat {
        case .pokedex:     return "\(PMDWikiDatabase.pokedex.count)"
        case .dungeons:    return "\(PMDWikiDatabase.dungeons.count)"
        case .bosses:      return "\(PMDWikiDatabase.bosses.count)"
        case .items:       return "\(gameItems.entries.count + PMDWikiDatabase.items.count)"
        case .story:       return "\(PMDExtraData.fullWalkthrough.count) Ch"
        case .episodes:    return "\(PMDWikiDatabase.specialEpisodes.count)"
        case .iq:          return "A–J"
        case .hazards:     return "\(PMDWikiEncyclopedia.traps.count + PMDWikiEncyclopedia.conditions.count)"
        case .legendaries: return "\(PMDWikiEncyclopedia.legendaries.count)"
        case .mechanics:   return "\(PMDExtraData.mechanicGuides.count + PMDWikiEncyclopedia.extraMechanics.count)"
        }
    }

    @ViewBuilder
    private func globalSearchResults(t: PMDAppTheme, query: String) -> some View {
        let pokes = PMDWikiDatabase.pokedex.filter {
            $0.name.localizedCaseInsensitiveContains(query) || String($0.id) == query || $0.types.joined(separator: " ").localizedCaseInsensitiveContains(query)
        }.prefix(6)
        let items = (gameItems.entries + PMDWikiDatabase.items).filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.effect.localizedCaseInsensitiveContains(query)
        }.prefix(6)
        let dungeons = PMDWikiDatabase.dungeons.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.boss.localizedCaseInsensitiveContains(query) || $0.overview.localizedCaseInsensitiveContains(query)
        }.prefix(6)
        let bosses = PMDWikiDatabase.bosses.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.location.localizedCaseInsensitiveContains(query)
        }.prefix(5)
        let skills = PMDWikiEncyclopedia.iqSkills.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.effect.localizedCaseInsensitiveContains(query)
        }.prefix(5)
        let traps = PMDWikiEncyclopedia.traps.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.effect.localizedCaseInsensitiveContains(query)
        }.prefix(5)
        let chapters = PMDExtraData.fullWalkthrough.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.dungeon.localizedCaseInsensitiveContains(query)
        }.prefix(4)

        let total = pokes.count + items.count + dungeons.count + bosses.count + skills.count + traps.count + chapters.count
        if total == 0 {
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.title2)
                    .foregroundColor(t.secondaryText)
                Text("No results for \"\(query)\"")
                    .font(.subheadline.bold())
                Text("Try searching a Pokémon, item, dungeon, boss, IQ skill, or trap.")
                    .font(.caption)
                    .foregroundColor(t.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .pmdCard()
        } else {
            if !pokes.isEmpty {
                searchGroupHeader("Pokémon", t: t)
                ForEach(Array(pokes)) { p in
                    Button { navPath.append(.article(.pokemon(p))) } label: {
                        HStack(spacing: 10) {
                            CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(String(format: "#%03d %@", p.id, p.name)).font(.subheadline.bold())
                                Text(p.types.joined(separator: " / ")).font(.caption2).foregroundColor(t.accent)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(t.secondaryText)
                        }
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !items.isEmpty {
                searchGroupHeader("Items", t: t)
                ForEach(Array(items)) { item in
                    Button { navPath.append(.article(.item(item))) } label: {
                        HStack(spacing: 10) {
                            CachedItemSpriteView(spriteKey: item.spriteKey, tintColor: t.gold, size: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name).font(.subheadline.bold())
                                Text(item.effect).font(.caption2).foregroundColor(t.secondaryText).lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(t.secondaryText)
                        }
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !dungeons.isEmpty {
                searchGroupHeader("Dungeons", t: t)
                ForEach(Array(dungeons)) { d in
                    Button { navPath.append(.article(.dungeon(d))) } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.name).font(.subheadline.bold())
                                Text("\(d.arc) • \(d.floors)").font(.caption2).foregroundColor(t.accent)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(t.secondaryText)
                        }
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !bosses.isEmpty {
                searchGroupHeader("Bosses", t: t)
                ForEach(Array(bosses)) { b in
                    Button { navPath.append(.article(.boss(b))) } label: {
                        HStack(spacing: 10) {
                            CachedPokemonPortrait(dexID: b.id, fallbackSymbol: "flame.fill", size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(b.name).font(.subheadline.bold())
                                Text("\(b.location) • \(b.hp)").font(.caption2).foregroundColor(t.gold)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(t.secondaryText)
                        }
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !skills.isEmpty {
                searchGroupHeader("IQ Skills", t: t)
                ForEach(Array(skills)) { s in
                    Button { navPath.append(.category(.iq)) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(s.name).font(.subheadline.bold())
                                Spacer()
                                Text(s.iqRequired).font(.caption2.bold()).foregroundColor(t.gold)
                            }
                            Text(s.effect).font(.caption2).foregroundColor(t.secondaryText).lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !traps.isEmpty {
                searchGroupHeader("Dungeon Traps", t: t)
                ForEach(Array(traps)) { tr in
                    Button { navPath.append(.category(.hazards)) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(tr.name).font(.subheadline.bold())
                                Spacer()
                                Text(tr.danger).font(.caption2.bold()).foregroundColor(.orange)
                            }
                            Text(tr.effect).font(.caption2).foregroundColor(t.secondaryText).lineLimit(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            if !chapters.isEmpty {
                searchGroupHeader("Story Chapters", t: t)
                ForEach(Array(chapters)) { ch in
                    Button { navPath.append(.article(.chapter(ch))) } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(ch.chapter): \(ch.title)").font(.subheadline.bold())
                                Text(ch.dungeon).font(.caption2).foregroundColor(t.gold)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundColor(t.secondaryText)
                        }
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func searchGroupHeader(_ title: String, t: PMDAppTheme) -> some View {
        Text(title.uppercased())
            .font(.caption.bold())
            .tracking(0.8)
            .foregroundColor(t.gold)
            .padding(.top, 4)
    }
}

private struct WikiCategoryDetailScreen: View {
    let category: WikiCategory
    let onOpenArticle: (WikiArticleTarget) -> Void

    @ObservedObject private var gameItems = SkyItemLibrary.shared
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var searchText: String = ""
    @State private var pokedexFilter: PokedexFilter = .all
    @State private var itemFilter: ItemCategoryFilter = .all
    @State private var isGridView: Bool = true
    @State private var showingItemImporter = false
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
        Group {
            switch category {
            case .iq:
                WikiIQEncyclopediaView()
            case .hazards:
                WikiTrapsAndConditionsView()
            case .legendaries:
                WikiLegendariesAndRanksView(onNavigate: onOpenArticle)
            default:
                VStack(spacing: 10) {
                    if category != .episodes {
                        searchAndFilterBar(t: t)
                    }
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            wikiCategoryContent(t: t)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                    }
                }
                .background(PMDAtmosphericBackground())
                .navigationTitle(category.rawValue)
                .navigationBarTitleDisplayMode(.inline)
                .sheet(isPresented: $showingItemImporter) {
                    SkyDocumentPicker { url in
                        gameItems.importAndReport(url)
                        showingItemImporter = false
                    } onCancel: {
                        showingItemImporter = false
                    }
                }
            }
        }
    }

    private func searchAndFilterBar(t: PMDAppTheme) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(t.secondaryText)
                TextField("Filter \(category.rawValue)...", text: $searchText)
                    .foregroundColor(t.primaryText)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(t.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(10)
            .background(t.cardBackground, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder.opacity(0.55), lineWidth: 1))

            if category == .pokedex {
                Menu {
                    ForEach(PokedexFilter.allCases) { f in
                        Button(f.rawValue) { pokedexFilter = f }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(pokedexFilter == .all ? "Filter" : pokedexFilter.rawValue)
                            .font(.caption.bold())
                            .lineLimit(1)
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .background(pokedexFilter == .all ? t.panelSurface : t.gold, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(pokedexFilter == .all ? t.primaryText : t.inkText)
                }

                Button {
                    withAnimation { isGridView.toggle() }
                } label: {
                    Image(systemName: isGridView ? "list.bullet" : "square.grid.3x3.fill")
                        .padding(10)
                        .background(t.panelSurface, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundColor(t.gold)
                }
                .buttonStyle(.plain)
            } else if category == .items {
                Menu {
                    ForEach(ItemCategoryFilter.allCases) { f in
                        Button(f.rawValue) { itemFilter = f }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(itemFilter == .all ? "Category" : itemFilter.rawValue)
                            .font(.caption.bold())
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.caption2.bold())
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .background(itemFilter == .all ? t.panelSurface : t.gold, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(itemFilter == .all ? t.primaryText : t.inkText)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    @ViewBuilder
    private func wikiCategoryContent(t: PMDAppTheme) -> some View {
        switch category {
        case .story:
            storyListSection(t: t)
        case .pokedex:
            pokedexListSection(t: t)
        case .items:
            itemsListSection(t: t)
        case .dungeons:
            dungeonsOnlySection(t: t)
        case .bosses:
            bossesOnlySection(t: t)
        case .episodes:
            episodesListSection(t: t)
        case .mechanics:
            mechanicsListSection(t: t)
        case .iq, .hazards, .legendaries:
            EmptyView()
        }
    }

    @ViewBuilder
    private func storyListSection(t: PMDAppTheme) -> some View {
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
                        onOpenArticle(.chapter(ch))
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
    }

    @ViewBuilder
    private func pokedexListSection(t: PMDAppTheme) -> some View {
        if isGridView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(filteredPokedex) { p in
                    Button {
                        onOpenArticle(.pokemon(p))
                    } label: {
                        VStack(spacing: 5) {
                            CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 64)
                            Text(String(format: "#%03d", p.id))
                                .font(.caption2.monospacedDigit())
                                .foregroundColor(t.gold)
                            Text(p.name)
                                .font(.caption.bold())
                                .lineLimit(1)
                            Text(p.types.joined(separator: " / "))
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
                    onOpenArticle(.pokemon(p))
                } label: {
                    HStack(spacing: 12) {
                        CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 54)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(String(format: "#%03d %@", p.id, p.name))
                                    .font(.headline)
                                Spacer()
                                Text(PMDWikiDatabase.locations(p.name).isEmpty ? "Dex" : "Floors")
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
    }

    @ViewBuilder
    private func itemsListSection(t: PMDAppTheme) -> some View {
        ItemImportButton(library: gameItems) {
            showingItemImporter = true
        }
        HStack {
            Text("\(filteredItems.count) items shown")
                .font(.caption.bold())
                .foregroundColor(t.accent)
            Spacer()
            if itemFilter != .all || !searchText.isEmpty {
                Button("Reset filters") {
                    itemFilter = .all
                    searchText = ""
                }
                .font(.caption.bold())
                .foregroundColor(t.gold)
            }
        }
        ForEach(filteredItems) { item in
            Button {
                onOpenArticle(.item(item))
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
    }

    @ViewBuilder
    private func bossesOnlySection(t: PMDAppTheme) -> some View {
        ForEach(filteredBosses) { b in
            Button {
                onOpenArticle(.boss(b))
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
    }

    @ViewBuilder
    private func dungeonsOnlySection(t: PMDAppTheme) -> some View {
        ForEach(filteredDungeons) { d in
            Button {
                onOpenArticle(.dungeon(d))
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(d.name)
                            .font(.headline)
                        Text("\(d.arc) • \(d.floors)")
                            .font(.caption.bold())
                            .foregroundColor(t.accent)
                        if !d.boss.isEmpty && d.boss != "None" {
                            Text("Boss: \(d.boss)")
                                .font(.caption2)
                                .foregroundColor(t.secondaryText)
                        }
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
    }

    @ViewBuilder
    private func episodesListSection(t: PMDAppTheme) -> some View {
        ForEach(PMDWikiDatabase.specialEpisodes) { ep in
            Button {
                onOpenArticle(.episode(ep))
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
    }

    @ViewBuilder
    private func mechanicsListSection(t: PMDAppTheme) -> some View {
        FullPersonalityQuizView()

        Text("Explorers of Sky Field Guides")
            .font(.headline)
            .foregroundColor(t.gold)
            .frame(maxWidth: .infinity, alignment: .leading)
        ForEach(filteredMechanicGuides) { guide in
            VStack(alignment: .leading, spacing: 8) {
                Label(guide.title, systemImage: guide.icon)
                    .font(.subheadline.bold())
                    .foregroundColor(t.accent)
                Text(guide.summary)
                    .font(.caption.bold())
                    .foregroundColor(t.gold)
                Text(guide.details)
                    .font(.caption)
                    .foregroundColor(t.primaryText)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                let resolvedLinks = guide.relatedLinks.compactMap { name -> (String, WikiArticleTarget)? in
                    guard let target = PMDWikiDatabase.resolveArticle(named: name) else { return nil }
                    return (name, target)
                }
                if !resolvedLinks.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(resolvedLinks, id: \.0) { title, target in
                                Button {
                                    onOpenArticle(target)
                                } label: {
                                    Label(title, systemImage: "arrow.right.circle.fill")
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 5)
                                        .background(t.background, in: Capsule())
                                        .foregroundColor(t.accent)
                                        .overlay(Capsule().stroke(t.accent.opacity(0.5), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pmdCard()
        }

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

        Text("IQ Groups (A–J)")
            .font(.headline)
            .foregroundColor(t.gold)
            .frame(maxWidth: .infinity, alignment: .leading)
        ForEach(PMDWikiEncyclopedia.allIQGroups) { g in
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
        let items = gameItems.entries + PMDWikiDatabase.items
        return items.filter { item in
            itemFilter.matches(item) &&
            (searchText.isEmpty ||
             item.name.localizedCaseInsensitiveContains(searchText) ||
             item.fullArticle.localizedCaseInsensitiveContains(searchText) ||
             item.category.localizedCaseInsensitiveContains(searchText))
        }
    }

    private var filteredMechanicGuides: [MechanicGuideEntry] {
        let all = PMDExtraData.mechanicGuides + PMDWikiEncyclopedia.extraMechanics
        return searchText.isEmpty ? all : all.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.summary.localizedCaseInsensitiveContains(searchText) ||
            $0.details.localizedCaseInsensitiveContains(searchText)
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

struct WikiArticleDetailView: View {
    let target: WikiArticleTarget
    let onNavigate: (WikiArticleTarget) -> Void
    var onDismissSheet: (() -> Void)? = nil

    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                switch target {
                case .chapter(let ch):
                    chapterArticle(ch: ch, t: t)
                case .episode(let ep):
                    episodeArticle(ep: ep, t: t)
                case .item(let item):
                    itemArticle(item: item, t: t)
                case .dungeon(let d):
                    dungeonArticle(d: d, t: t)
                case .boss(let b):
                    bossArticle(b: b, t: t)
                case .pokemon(let p):
                    pokemonArticle(p: p, t: t)
                }
            }
            .padding()
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle(articleTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func chapterArticle(ch: StoryChapterGuide, t: PMDAppTheme) -> some View {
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
    }

    @ViewBuilder
    private func episodeArticle(ep: SpecialEpisodeArticle, t: PMDAppTheme) -> some View {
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
    }

    @ViewBuilder
    private func itemArticle(item: WikiItemEntry, t: PMDAppTheme) -> some View {
        HStack(spacing: 16) {
            CachedItemSpriteView(spriteKey: item.spriteKey, tintColor: t.gold, size: 72)
            VStack(alignment: .leading, spacing: 5) {
                Text(item.category.uppercased())
                    .font(.caption2.bold())
                    .foregroundColor(t.gold)
                Text(item.name)
                    .font(.title2.bold())
                if !item.buyPrice.isEmpty { Text("Kecleon Buy Price: \(item.buyPrice)")
                    .font(.caption.bold())
                    .foregroundColor(t.accent) }
            }
            Spacer()
        }
        .pmdCard()

        if let reward = resolveWonderMailItem(for: item) {
            Button {
                onDismissSheet?()
                PMDRouter.shared.openWonderMail(rewardItem: reward)
            } label: {
                Label("Generate Wonder Mail S for \(reward.name)", systemImage: "envelope.badge.fill")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: true))
        }

        articleSection(title: "In-Depth Item Mechanics", icon: "bag.fill", bodyText: item.fullArticle, accent: t.gold)
        if !item.howToGet.isEmpty { articleSection(title: "Where to Find / Farm", icon: "mappin.and.ellipse", bodyText: item.howToGet, accent: t.accent) }
        if item.id.hasPrefix("sky-") {
            Text("Imported from your European Sky game").font(.caption)
        } else {
            Link("Online sprite reference · Serebii", destination: URL(string: "https://www.serebii.net/dungeonsky/items.shtml")!)
        }
        WikiCrossLinksSection(links: item.relatedLinks, onNavigate: onNavigate)
    }

    @ViewBuilder
    private func dungeonArticle(d: WikiDungeonEntry, t: PMDAppTheme) -> some View {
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

        if let dungeonInfo = resolveWonderMailDungeon(for: d) {
            Button {
                onDismissSheet?()
                PMDRouter.shared.openWonderMail(dungeonID: dungeonInfo.id, floor: min(2, dungeonInfo.maxFloor))
            } label: {
                Label("Generate Wonder Mail S in \(dungeonInfo.name)", systemImage: "envelope.badge.fill")
            }
            .buttonStyle(PMDActionButtonStyle(prominent: true))
        }

        if !d.id.hasPrefix("atlas-") {
        articleSection(title: "Dungeon Overview", icon: "map.fill", bodyText: d.overview, accent: t.gold)
        articleSection(title: "Boss & Key Loot (\(d.boss))", icon: "sparkles", bodyText: "Key Loot: \(d.keyLoot)\n\nField Strategy: \(d.tips)", accent: t.accent)
        }
        if let list = PMDWikiDatabase.encounters[d.name] {
            VStack(alignment: .leading, spacing: 8) {
                Label("Wild Pokémon by Floor (\(list.rows.count))", systemImage: "stairs")
                    .font(.headline)
                    .foregroundColor(t.gold)
                ForEach(Array(list.rows.enumerated()), id: \.offset) { _, row in
                    let rawName = row.first ?? ""
                    let cleanName = rawName.split(separator: "(").first.map { String($0).trimmingCharacters(in: .whitespaces) } ?? rawName
                    let floorsText = row.count > 1 ? row[1] : ""
                    let match = PMDWikiDatabase.pokedex.first { $0.name.caseInsensitiveCompare(cleanName) == .orderedSame }
                    if let poke = match {
                        Button {
                            onNavigate(.pokemon(poke))
                        } label: {
                            HStack(spacing: 10) {
                                CachedPokemonPortrait(dexID: poke.id, fallbackSymbol: "sparkles", size: 34)
                                Text(rawName)
                                    .font(.caption.bold())
                                    .foregroundColor(t.primaryText)
                                Spacer()
                                Text(floorsText)
                                    .font(.caption2.bold().monospacedDigit())
                                    .foregroundColor(t.accent)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(t.secondaryText)
                            }
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(t.panelSurface.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)
                    } else {
                        HStack {
                            Text(rawName)
                                .font(.caption.bold())
                                .foregroundColor(t.primaryText)
                            Spacer()
                            Text(floorsText)
                                .font(.caption2.bold().monospacedDigit())
                                .foregroundColor(t.accent)
                        }
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(t.panelSurface.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .pmdCard()
        }
        WikiCrossLinksSection(links: d.relatedLinks, onNavigate: onNavigate)
    }

    @ViewBuilder
    private func bossArticle(b: WikiBossEntry, t: PMDAppTheme) -> some View {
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
    }

    @ViewBuilder
    private func pokemonArticle(p: BundledPokemonEntry, t: PMDAppTheme) -> some View {
        HStack(spacing: 16) {
            CachedPokemonPortrait(dexID: p.id, emotion: "Normal", fallbackSymbol: "sparkles", size: 82)
            VStack(alignment: .leading, spacing: 6) {
                Text(String(format: "#%03d %@", p.id, p.name))
                    .font(.title2.bold())
                Text(p.types.joined(separator: " / "))
                    .font(.subheadline.bold())
                    .foregroundColor(t.accent)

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

        let locations = PMDWikiDatabase.locations(p.name)
        if !locations.isEmpty {
            articleSection(title: "Where to find \(p.name)", icon: "map", bodyText: locations.joined(separator: "\n"), accent: t.gold)
            WikiCrossLinksSection(links: Array(Set(locations.map { $0.components(separatedBy: " • ")[0] })).sorted(), onNavigate: onNavigate)
        }

        VStack(alignment: .leading, spacing: 10) {
            Text("Main-series base stats · PokéAPI")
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

    private func resolveWonderMailItem(for item: WikiItemEntry) -> NamedID? {
        if item.id.hasPrefix("sky-"),
           let parsed = Int(item.id.dropFirst(4)),
           (1...1399).contains(parsed) {
            return NamedID(id: parsed, name: item.name)
        }
        if let exact = PMDGameData.items.first(where: { $0.name.caseInsensitiveCompare(item.name) == .orderedSame }) {
            return exact
        }
        if let imported = SkyItemLibrary.shared.entries.first(where: { $0.name.caseInsensitiveCompare(item.name) == .orderedSame }),
           imported.id.hasPrefix("sky-"),
           let parsed = Int(imported.id.dropFirst(4)),
           (1...1399).contains(parsed) {
            return NamedID(id: parsed, name: imported.name)
        }
        return nil
    }

    private func resolveWonderMailDungeon(for d: WikiDungeonEntry) -> DungeonInfo? {
        if let exact = PMDGameData.dungeons.first(where: { $0.name.caseInsensitiveCompare(d.name) == .orderedSame }) {
            return exact
        }
        if d.name.hasPrefix("Zero Isle") {
            return PMDGameData.dungeons.first { $0.name == "Zero Isle North" }
        }
        return nil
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
