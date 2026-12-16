import SwiftUI

enum WikiCategory: String, CaseIterable, Identifiable {
    case pokedex = "Pokédex (493)"
    case starters = "Starters"
    case items = "Items & Sprites"
    case dungeons = "Dungeons"
    case bosses = "Bosses"
    case iqSkills = "IQ & Ranks"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .pokedex:  return "square.grid.2x2.fill"
        case .starters: return "pawprint.fill"
        case .items:    return "bag.fill"
        case .dungeons: return "map.fill"
        case .bosses:   return "flame.fill"
        case .iqSkills: return "brain.head.profile"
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
    let spriteKey: String
    let category: String
    let buyPrice: String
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

struct PMDWikiDatabase {
    static let pokedex: [BundledPokemonEntry] = {
        if let url = Bundle.main.url(forResource: "pmd_pokedex_493", withExtension: "json", subdirectory: "Resources"),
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

    static let itemSpriteKeys: [(String, String)] = [
        ("reviver_seed", "revival-herb"),
        ("golden_seed", "miracle-seed"),
        ("joy_seed", "energy-root"),
        ("pure_seed", "white-herb"),
        ("violent_seed", "power-herb"),
        ("vile_seed", "mental-herb"),
        ("oran_berry", "oran-berry"),
        ("sitrus_berry", "sitrus-berry"),
        ("pecha_berry", "pecha-berry"),
        ("cheri_berry", "cheri-berry"),
        ("apple", "leftovers"),
        ("golden_apple", "golden-razz-berry"),
        ("nectar", "honey"),
        ("ginseng", "hp-up"),
        ("wonder_gummi", "rare-candy"),
        ("red_gummi", "occa-berry"),
        ("blue_gummi", "passho-berry"),
        ("grass_gummi", "rindo-berry"),
        ("yellow_gummi", "wacan-berry"),
        ("sky_gummi", "coba-berry"),
        ("royal_gummi", "haban-berry"),
        ("friend_bow", "destiny-knot"),
        ("golden_mask", "amulet-coin"),
        ("xray_specs", "wide-lens"),
        ("mobile_scarf", "choice-scarf"),
        ("tight_belt", "black-belt"),
        ("space_globe", "adamant-orb"),
        ("secret_slab", "odd-keystone"),
        ("escape_orb", "smoke-ball"),
        ("luminous_orb", "light-ball"),
        ("link_cable", "dubious-disc"),
        ("sun_ribbon", "sun-stone"),
        ("lunar_ribbon", "moon-stone"),
        ("gracidea", "gracidea")
    ]

    static func fallbackIcon(for key: String) -> String {
        if key.contains("seed") { return "leaf.circle.fill" }
        if key.contains("berry") { return "drop.circle.fill" }
        if key.contains("gummi") { return "hexagon.fill" }
        if key.contains("orb") { return "circle.hexagongrid.fill" }
        if key.contains("bow") || key.contains("scarf") || key.contains("ribbon") { return "gift.fill" }
        return "sparkles"
    }

    static let items: [WikiItemEntry] = [
        WikiItemEntry(id: "i1", name: "Reviver Seed", spriteKey: "reviver_seed", category: "Seeds", buyPrice: "800 Poké", effect: "Automatically revives a fainted teammate with full HP, PP, and cured status.", howToGet: "Kecleon Shops, Dojo, Wonder Mail S"),
        WikiItemEntry(id: "i2", name: "Golden Seed", spriteKey: "golden_seed", category: "Seeds", buyPrice: "6,000 Poké", effect: "Raises the consumer's Level by +5 in Explorers of Sky (or +1 in earlier versions).", howToGet: "Zero Isle, Wonder Mail S Presets"),
        WikiItemEntry(id: "i3", name: "Joy Seed", spriteKey: "joy_seed", category: "Seeds", buyPrice: "3,000 Poké", effect: "Raises the consumer's Level by +1 immediately.", howToGet: "Kecleon Shops, Treasure Boxes, Wonder Mail S"),
        WikiItemEntry(id: "i4", name: "Pure Seed", spriteKey: "pure_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Warps the user directly to the stairs room on the current floor.", howToGet: "Kecleon Shops, Dungeons"),
        WikiItemEntry(id: "i5", name: "Violent Seed", spriteKey: "violent_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Maximizes both Attack and Special Attack (+10 stages) for the entire floor.", howToGet: "Kecleon Shops, Boss Prep"),
        WikiItemEntry(id: "i6", name: "Vile Seed", spriteKey: "vile_seed", category: "Seeds", buyPrice: "600 Poké", effect: "Drops target's Defense and Special Defense to minimum—devastating on Primal Dialga.", howToGet: "Kecleon Shops, Dungeons"),
        WikiItemEntry(id: "i7", name: "Oran Berry & Sitrus Berry", spriteKey: "oran_berry", category: "Berries", buyPrice: "50 / 500 Poké", effect: "Oran restores 100 HP; Sitrus restores 100 HP and permanently increases Max HP by +2 if eaten at full HP.", howToGet: "Every Dungeon, Kecleon Shops"),
        WikiItemEntry(id: "i8", name: "Wonder Gummi", spriteKey: "wonder_gummi", category: "Gummis & Drinks", buyPrice: "1,500 Poké", effect: "+15 IQ to ANY Pokémon type, plus huge stat boosts when blended at Spinda's Café.", howToGet: "Marine Resort, Zero Isle, Wonder Mail S"),
        WikiItemEntry(id: "i9", name: "Type Gummis (17 Colors)", spriteKey: "royal_gummi", category: "Gummis & Drinks", buyPrice: "800 Poké", effect: "Same type: +7 IQ | Super-effective: +4 IQ | Neutral: +3 IQ | Resist: +2 IQ | Immune: +1 IQ.", howToGet: "Kecleon Shops, Spinda's Café"),
        WikiItemEntry(id: "i10", name: "Ginseng & Nectar", spriteKey: "ginseng", category: "Gummis & Drinks", buyPrice: "2,000 Poké", effect: "Ginseng permanently boosts the power of the user's first linked/set move by +1 (or +3). Nectar grants +10 IQ.", howToGet: "Post-game Dungeons, Spinda's Café"),
        WikiItemEntry(id: "i11", name: "Golden Mask / Amber Tear", spriteKey: "golden_mask", category: "Recruit Gear", buyPrice: "9,999 Poké", effect: "Adds +24% recruitment bonus—essential for recruiting Kecleon (-33.9% base rate).", howToGet: "Zero Isle North B75F / Zero Isle West B40F"),
        WikiItemEntry(id: "i12", name: "Friend Bow", spriteKey: "friend_bow", category: "Recruit Gear", buyPrice: "3,500 Poké", effect: "Adds +10% recruitment bonus when held by the team leader.", howToGet: "Mt. Travail / Spinda's Café / Wonder Mail S"),
        WikiItemEntry(id: "i13", name: "Secret Slab & Mystery Part", spriteKey: "secret_slab", category: "Legend Unlocks", buyPrice: "4,000 Poké", effect: "Keep in Treasure Bag to spawn Mew, Celebi, Lugia, Ho-Oh, Latias, Latios, Darkrai, and Deoxys.", howToGet: "Challenge Letter Missions or Wonder Mail S"),
        WikiItemEntry(id: "i14", name: "X-Ray Specs", spriteKey: "xray_specs", category: "Held Gear", buyPrice: "4,500 Poké", effect: "Reveals all enemy and item locations across the entire floor map.", howToGet: "Kecleon Shops, Treasure Boxes"),
        WikiItemEntry(id: "i15", name: "Mobile Scarf", spriteKey: "mobile_scarf", category: "Held Gear", buyPrice: "5,000 Poké", effect: "Lets the holder walk through walls, water, and lava (drains Belly faster).", howToGet: "Kecleon Shops, Post-Game Dungeons"),
        WikiItemEntry(id: "i16", name: "Tight Belt", spriteKey: "tight_belt", category: "Held Gear", buyPrice: "4,000 Poké", effect: "Prevents Belly from dropping while walking (except when passing through walls).", howToGet: "Zero Isle, Treasure Boxes"),
        WikiItemEntry(id: "i17", name: "Space Globe (3★ Exclusive)", spriteKey: "space_globe", category: "Exclusive 1★–3★", buyPrice: "Trade Only", effect: "Doubles the damage of ALL moves used by the holder regardless of Pokémon species.", howToGet: "Destiny Tower 99F or Spinda's Café Swap"),
        WikiItemEntry(id: "i18", name: "Escape Orb & Luminous Orb", spriteKey: "escape_orb", category: "Orbs", buyPrice: "150 / 300 Poké", effect: "Escape Orb safely exits a dungeon keeping all items/money. Luminous Orb reveals the entire floor map.", howToGet: "Kecleon Shops, Dungeons"),
        WikiItemEntry(id: "i19", name: "Link Cable, Sun & Lunar Ribbon", spriteKey: "link_cable", category: "Evolution", buyPrice: "3,000 Poké", effect: "Trigger trade/happiness evolutions at Luminous Spring (e.g., Riolu → Lucario with Sun Ribbon + 2★ IQ).", howToGet: "Kecleon Shops, Post-Game Dungeons"),
        WikiItemEntry(id: "i20", name: "Gracidea", spriteKey: "gracidea", category: "Special", buyPrice: "Key Item", effect: "Transforms Shaymin into Sky Forme inside dungeons (Grass/Flying type with Serene Grace).", howToGet: "Sky Peak Summit / Shaymin Village")
    ]

    static let starters: [WikiStarterEntry] = [
        WikiStarterEntry(id: 25, name: "Pikachu", type: "Electric", iqGroup: "D", role: "Hero / Partner", nature: "Brave (M) / Hasty (F)", signatureMove: "Discharge / Agility", notes: "Room-wide Discharge + Agility makes Pikachu one of the strongest story & Monster House clearers."),
        WikiStarterEntry(id: 447, name: "Riolu", type: "Fighting", iqGroup: "C", role: "Hero Only", nature: "Sassy (M) / Bold (F)", signatureMove: "Focus Punch / Force Palm", notes: "Exclusive to Explorers of Sky! High offenses and IQ Group C (Concentrator, Intimidator)."),
        WikiStarterEntry(id: 403, name: "Shinx", type: "Electric", iqGroup: "C", role: "Hero / Partner", nature: "Hasty (M) / Quiet (F)", signatureMove: "Discharge / Crunch", notes: "Exclusive to Explorers of Sky! Intimidate ability + room-wide Discharge."),
        WikiStarterEntry(id: 37, name: "Vulpix", type: "Fire", iqGroup: "G", role: "Hero / Partner", nature: "Relaxed (F Only)", signatureMove: "Imprison / Flamethrower", notes: "Exclusive to Explorers of Sky! Imprison completely shuts down tough bosses like Dialga."),
        WikiStarterEntry(id: 133, name: "Eevee", type: "Normal", iqGroup: "F", role: "Hero / Partner", nature: "Jolly (F Only)", signatureMove: "Adaptability Tackle / Shadow Ball", notes: "Exclusive to Explorers of Sky! Adaptability doubles STAB damage; watch out for Run Away at low HP."),
        WikiStarterEntry(id: 231, name: "Phanpy", type: "Ground", iqGroup: "E", role: "Hero / Partner", nature: "Relaxed (M Only)", signatureMove: "Rollout / Earthquake", notes: "Exclusive to Explorers of Sky! Multi-hit Rollout shreds bosses; Pickup finds extra items."),
        WikiStarterEntry(id: 300, name: "Skitty", type: "Normal", iqGroup: "G", role: "Hero / Partner", nature: "Naive (F Only)", signatureMove: "DoubleSlap / Sing / Blizzard", notes: "Normalize boosts every move with STAB; DoubleSlap + Sing trivializes boss fights."),
        WikiStarterEntry(id: 1, name: "Bulbasaur", type: "Grass / Poison", iqGroup: "F", role: "Hero / Partner", nature: "Lonely (M) / Docile (F)", signatureMove: "Sleep Powder / Razor Leaf", notes: "Sleep Powder + Razor Leaf crits + immunity to poison make dungeons effortless."),
        WikiStarterEntry(id: 4, name: "Charmander", type: "Fire", iqGroup: "C", role: "Hero / Partner", nature: "Docile (M) / Brave (F)", signatureMove: "Smokescreen / Heat Wave", notes: "Smokescreen inflicts Whiffer status on bosses, preventing them from landing hits."),
        WikiStarterEntry(id: 7, name: "Squirtle", type: "Water", iqGroup: "E", role: "Hero / Partner", nature: "Quirky (M) / Bold (F)", signatureMove: "Bubble / Hydro Pump / Blizzard", notes: "High bulk and access to Blizzard TM for full-room clearing."),
        WikiStarterEntry(id: 152, name: "Chikorita", type: "Grass", iqGroup: "H", role: "Hero / Partner", nature: "Calm (M) / Quiet (F)", signatureMove: "Razor Leaf / Aromatherapy", notes: "IQ Group H grants Fast Friend & Map Surveyor; great team support."),
        WikiStarterEntry(id: 155, name: "Cyndaquil", type: "Fire", iqGroup: "C", role: "Hero / Partner", nature: "Timid (M) / Calm (F)", signatureMove: "Smokescreen / Lava Plume", notes: "Smokescreen + Lava Plume makes boss fights and Monster Houses safe."),
        WikiStarterEntry(id: 158, name: "Totodile", type: "Water", iqGroup: "E", role: "Hero / Partner", nature: "Jolly (M) / Sassy (F)", signatureMove: "Ice Fang / Crunch / Blizzard", notes: "Strong physical movepool with Ice Fang for Grass/Dragon coverage."),
        WikiStarterEntry(id: 252, name: "Treecko", type: "Grass", iqGroup: "D", role: "Hero / Partner", nature: "Quiet (M) / Hardy (F)", signatureMove: "Agility / Giga Drain / Bullet Seed", notes: "Agility + multi-hit Bullet Seed gives unmatched boss DPS."),
        WikiStarterEntry(id: 255, name: "Torchic", type: "Fire", iqGroup: "C", role: "Hero / Partner", nature: "Hardy (M) / Rash (F)", signatureMove: "Mirror Move / Flamethrower", notes: "Mirror Move reflects boss attacks back while nullifying incoming damage."),
        WikiStarterEntry(id: 258, name: "Mudkip", type: "Water", iqGroup: "E", role: "Hero / Partner", nature: "Rash (M) / Lonely (F)", signatureMove: "Endeavor / Mud-Slap / Blizzard", notes: "Mud-Slap drops boss accuracy; Endeavor chunks high-HP bosses."),
        WikiStarterEntry(id: 387, name: "Turtwig", type: "Grass", iqGroup: "E", role: "Hero / Partner", nature: "Bold (M) / Timid (F)", signatureMove: "Razor Leaf / Synthesis / Bite", notes: "Tanky frontline starter with reliable self-healing."),
        WikiStarterEntry(id: 390, name: "Chimchar", type: "Fire", iqGroup: "C", role: "Hero / Partner", nature: "Naive (M) / Impish (F)", signatureMove: "Fury Swipes / Flamethrower", notes: "Multi-hit Fury Swipes + Nasty Plot scales rapidly."),
        WikiStarterEntry(id: 393, name: "Piplup", type: "Water", iqGroup: "F", role: "Hero / Partner", nature: "Impish (M) / Quirky (F)", signatureMove: "BubbleBeam / Drill Peck / Blizzard", notes: "IQ Group F gives Gap Prober and great coverage."),
        WikiStarterEntry(id: 446, name: "Munchlax", type: "Normal", iqGroup: "E", role: "Partner Only", nature: "Partner Choice", signatureMove: "Metronome / Body Slam", notes: "High HP pool; Pickup ability generates free items every floor."),
        WikiStarterEntry(id: 52, name: "Meowth", type: "Normal", iqGroup: "G", role: "Partner Only", nature: "Partner Choice", signatureMove: "Fake Out / Fury Swipes", notes: "Technician boosts Fake Out & Fury Swipes; Pickup finds extra loot.")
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
}

struct PMDWikiView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @ObservedObject private var syncMgr = OfflineWikiSyncManager.shared

    @State private var selectedCategory: WikiCategory = .pokedex
    @State private var searchText: String = ""
    @State private var selectedPokemonDetail: BundledPokemonEntry?

    var body: some View {
        let t = themeMgr.current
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
                                .overlay(RoundedRectangle(cornerRadius: 20).stroke(t.cardBorder, lineWidth: 1))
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
            }
            .padding(10)
            .background(t.cardBackground)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder, lineWidth: 1))
            .padding(.horizontal)

            HStack {
                Label("Offline Archive (\(PMDWikiDatabase.pokedex.count) Pokémon)", systemImage: "checkmark.seal.fill")
                    .font(.caption2.bold())
                    .foregroundColor(t.gold)
                Spacer()
                Button {
                    Task { await syncMgr.startInitialSyncIfNeeded(force: true) }
                } label: {
                    Label("Re-sync Images", systemImage: "arrow.clockwise")
                        .font(.caption2.bold())
                        .foregroundColor(t.accent)
                }
            }
            .padding(.horizontal, 18)

            ScrollView {
                LazyVStack(spacing: 12) {
                    switch selectedCategory {
                    case .pokedex:
                        ForEach(filteredPokedex) { p in
                            Button {
                                selectedPokemonDetail = p
                            } label: {
                                HStack(spacing: 12) {
                                    CachedPokemonPortrait(dexID: p.id, fallbackSymbol: "sparkles", size: 54)
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(String(format: "#%03d %@", p.id, p.name))
                                                .font(.headline)
                                                .foregroundColor(t.primaryText)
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
                                        Text(p.recruitNote)
                                            .font(.caption2)
                                            .foregroundColor(t.secondaryText)
                                            .lineLimit(1)
                                    }
                                }
                                .pmdCard()
                            }
                            .buttonStyle(.plain)
                        }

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
                                    Text("Quiz Nature: \(s.nature)")
                                        .font(.caption2.bold())
                                        .foregroundColor(t.gold)
                                    Text("Key Moves: \(s.signatureMove)")
                                        .font(.caption2.bold())
                                        .foregroundColor(t.secondaryText)
                                    Text(s.notes)
                                        .font(.caption)
                                }
                            }
                            .pmdCard()
                        }

                    case .items:
                        ForEach(filteredItems) { item in
                            HStack(alignment: .top, spacing: 12) {
                                CachedItemSpriteView(spriteKey: item.spriteKey, tintColor: t.gold, size: 48)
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
                                    Text("Location: \(item.howToGet)")
                                        .font(.caption2.bold())
                                        .foregroundColor(t.secondaryText)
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
        .sheet(item: $selectedPokemonDetail) { p in
            PokemonDetailSheet(pokemon: p)
        }
    }

    private var filteredPokedex: [BundledPokemonEntry] {
        searchText.isEmpty ? PMDWikiDatabase.pokedex : PMDWikiDatabase.pokedex.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            String($0.id) == searchText ||
            $0.types.joined(separator: " ").localizedCaseInsensitiveContains(searchText) ||
            $0.iqGroup.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredStarters: [WikiStarterEntry] {
        searchText.isEmpty ? PMDWikiDatabase.starters : PMDWikiDatabase.starters.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.type.localizedCaseInsensitiveContains(searchText) || $0.nature.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredItems: [WikiItemEntry] {
        searchText.isEmpty ? PMDWikiDatabase.items : PMDWikiDatabase.items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) || $0.effect.localizedCaseInsensitiveContains(searchText) || $0.category.localizedCaseInsensitiveContains(searchText)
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

    private var filteredIQ: [WikiIQGroupEntry] {
        searchText.isEmpty ? PMDWikiDatabase.iqGroups : PMDWikiDatabase.iqGroups.filter {
            $0.group.localizedCaseInsensitiveContains(searchText) || $0.notableMembers.localizedCaseInsensitiveContains(searchText)
        }
    }
}

struct PokemonDetailSheet: View {
    let pokemon: BundledPokemonEntry
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared

    var body: some View {
        let t = themeMgr.current
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        CachedPokemonPortrait(dexID: pokemon.id, fallbackSymbol: "sparkles", size: 84)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(String(format: "#%03d %@", pokemon.id, pokemon.name))
                                .font(.title2.bold())
                            Text(pokemon.types.joined(separator: " / "))
                                .font(.subheadline.bold())
                                .foregroundColor(t.accent)
                            Text("IQ Group \(pokemon.iqGroup) • Base Recruit: \(String(format: "%.1f%%", pokemon.baseRecruitRate))")
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                        }
                        Spacer()
                    }
                    .pmdCard()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Recruitment Requirements")
                            .font(.headline)
                            .foregroundColor(t.gold)
                        Text(pokemon.recruitNote)
                            .font(.subheadline)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pmdCard()

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Base Stats Overview")
                            .font(.headline)
                            .foregroundColor(t.accent)
                        statBar(label: "HP", value: pokemon.hp, tint: .green)
                        statBar(label: "Attack", value: pokemon.atk, tint: .orange)
                        statBar(label: "Defense", value: pokemon.def, tint: .blue)
                        statBar(label: "Sp. Atk", value: pokemon.spAtk, tint: .purple)
                        statBar(label: "Sp. Def", value: pokemon.spDef, tint: .teal)
                        statBar(label: "Speed", value: pokemon.spd, tint: .yellow)
                    }
                    .pmdCard()
                }
                .padding()
            }
            .background(t.background.ignoresSafeArea())
            .navigationTitle(pokemon.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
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
