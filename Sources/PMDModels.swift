import Foundation

enum GameRegion: String, CaseIterable, Identifiable, Codable {
    case europe = "C2SP"
    case usa = "C2SE"
    case japan = "C2SJ"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .europe: return "Europe / Multi-5 (C2SP)"
        case .usa: return "USA / Australia (C2SE)"
        case .japan: return "Japan (C2SJ)"
        }
    }
}

enum MissionType: Int, CaseIterable, Identifiable {
    case rescueClient = 0
    case rescueTarget = 1
    case escort = 2
    case exploreWithClient = 3
    case prospectItem = 4
    case guideClient = 5
    case findItem = 6
    case deliverItem = 7
    case searchForClient = 8
    case takeItemFromOutlaw = 9
    case arrestOutlaw = 10
    case challengeRequest = 11
    case treasureMemo = 12

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .rescueClient: return "Rescue Client"
        case .rescueTarget: return "Rescue Target Pokémon"
        case .escort: return "Escort to Target"
        case .exploreWithClient: return "Explore with Client"
        case .prospectItem: return "Prospect for Item"
        case .guideClient: return "Guide Client"
        case .findItem: return "Find Lost Item"
        case .deliverItem: return "Deliver Item"
        case .searchForClient: return "Search for Client"
        case .takeItemFromOutlaw: return "Reclaim Item from Outlaw"
        case .arrestOutlaw: return "Arrest Outlaw"
        case .challengeRequest: return "Challenge Request (Boss)"
        case .treasureMemo: return "Treasure Memo"
        }
    }
}

enum RewardType: Int, CaseIterable, Identifiable {
    case cash = 0
    case cashPlusItem = 1
    case item = 2
    case itemPlusRandom = 3
    case mysteryItem = 4
    case mysteryEgg = 5
    case clientJoins = 6

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .cash: return "Poké (Cash)"
        case .cashPlusItem: return "Poké + ??? (Item)"
        case .item: return "Specific Item"
        case .itemPlusRandom: return "Item + ??? (Random)"
        case .mysteryItem: return "??? (Specific Item)"
        case .mysteryEgg: return "??? (Pokémon Egg)"
        case .clientJoins: return "??? (Client Joins Team)"
        }
    }
}

struct NamedID: Identifiable, Hashable {
    let id: Int
    let name: String
}

struct DungeonInfo: Identifiable, Hashable {
    let id: Int
    let name: String
    let maxFloor: Int
}

struct MissionPreset: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let missionType: MissionType
    let dungeonID: Int
    let floor: Int
    let rewardType: RewardType
    let rewardItemID: Int
}

struct SavedCodeEntry: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let category: String // "Wonder Mail S" or "A-OK Rescue"
    let region: String
    let code: String
    let dateCreated: Date
    var isFavorite: Bool
}

struct PMDGameData {
        static let presets: [MissionPreset] = [
        MissionPreset(title: "Blue Gummi", subtitle: "+7 IQ Water • Beach Cave B2F", icon: "drop.fill", missionType: .rescueClient, dungeonID: 1, floor: 2, rewardType: .item, rewardItemID: 120),
        MissionPreset(title: "Wonder Gummi", subtitle: "+15 IQ Any • Beach Cave B2F", icon: "sparkles", missionType: .rescueClient, dungeonID: 1, floor: 2, rewardType: .item, rewardItemID: 133),
        MissionPreset(title: "Nectar", subtitle: "+10 IQ Boost • Beach Cave B3F", icon: "drop.circle.fill", missionType: .rescueClient, dungeonID: 1, floor: 3, rewardType: .item, rewardItemID: 136),
        MissionPreset(title: "Golden Seed", subtitle: "+5 Levels • Beach Cave B2F", icon: "star.fill", missionType: .rescueClient, dungeonID: 1, floor: 2, rewardType: .item, rewardItemID: 99),
        MissionPreset(title: "Joy Seed", subtitle: "+1 Level • Beach Cave B3F", icon: "arrow.up.circle.fill", missionType: .rescueClient, dungeonID: 1, floor: 3, rewardType: .item, rewardItemID: 103),
        MissionPreset(title: "Ginseng", subtitle: "+Move Power • Beach Cave B2F", icon: "flame.fill", missionType: .rescueClient, dungeonID: 1, floor: 2, rewardType: .item, rewardItemID: 112),
        MissionPreset(title: "Friend Bow", subtitle: "+10% Recruit • Beach Cave B3F", icon: "heart.fill", missionType: .rescueClient, dungeonID: 1, floor: 3, rewardType: .item, rewardItemID: 448),
        MissionPreset(title: "Secret Slab", subtitle: "Spawn Legends • Beach Cave B2F", icon: "shield.lefthalf.filled", missionType: .rescueClient, dungeonID: 1, floor: 2, rewardType: .item, rewardItemID: 356),
        MissionPreset(title: "Mystery Part", subtitle: "Spawn Legends • Beach Cave B3F", icon: "cube.fill", missionType: .rescueClient, dungeonID: 1, floor: 3, rewardType: .item, rewardItemID: 357),
        MissionPreset(title: "Pokémon Egg", subtitle: "Nursery Egg • Beach Cave B3F", icon: "oval.fill", missionType: .rescueClient, dungeonID: 1, floor: 3, rewardType: .mysteryEgg, rewardItemID: 70)
    ]

    static let dungeons: [DungeonInfo] = [
        DungeonInfo(id: 1, name: "Beach Cave", maxFloor: 4),
        DungeonInfo(id: 3, name: "Drenched Bluff", maxFloor: 6),
        DungeonInfo(id: 4, name: "Mt. Bristle", maxFloor: 9),
        DungeonInfo(id: 6, name: "Waterfall Cave", maxFloor: 8),
        DungeonInfo(id: 7, name: "Apple Woods", maxFloor: 12),
        DungeonInfo(id: 8, name: "Craggy Coast", maxFloor: 9),
        DungeonInfo(id: 9, name: "Side Path", maxFloor: 5),
        DungeonInfo(id: 10, name: "Mt. Horn", maxFloor: 14),
        DungeonInfo(id: 11, name: "Rock Path", maxFloor: 5),
        DungeonInfo(id: 12, name: "Foggy Forest", maxFloor: 11),
        DungeonInfo(id: 13, name: "Forest Path", maxFloor: 5),
        DungeonInfo(id: 14, name: "Steam Cave", maxFloor: 8),
        DungeonInfo(id: 15, name: "Upper Steam Cave", maxFloor: 7),
        DungeonInfo(id: 17, name: "Amp Plains", maxFloor: 10),
        DungeonInfo(id: 18, name: "Far Amp Plains", maxFloor: 9),
        DungeonInfo(id: 20, name: "Northern Desert", maxFloor: 15),
        DungeonInfo(id: 21, name: "Quicksand Cave", maxFloor: 10),
        DungeonInfo(id: 22, name: "Quicksand Pit", maxFloor: 10),
        DungeonInfo(id: 24, name: "Crystal Cave", maxFloor: 11),
        DungeonInfo(id: 25, name: "Crystal Crossing", maxFloor: 13),
        DungeonInfo(id: 27, name: "Chasm Cave", maxFloor: 8),
        DungeonInfo(id: 28, name: "Dark Hill", maxFloor: 15),
        DungeonInfo(id: 29, name: "Sealed Ruin", maxFloor: 8),
        DungeonInfo(id: 30, name: "Deep Sealed Ruin", maxFloor: 6),
        DungeonInfo(id: 32, name: "Dusk Forest", maxFloor: 8),
        DungeonInfo(id: 33, name: "Deep Dusk Forest", maxFloor: 12),
        DungeonInfo(id: 34, name: "Treeshroud Forest", maxFloor: 20),
        DungeonInfo(id: 35, name: "Brine Cave", maxFloor: 9),
        DungeonInfo(id: 36, name: "Lower Brine Cave", maxFloor: 5),
        DungeonInfo(id: 38, name: "Hidden Land", maxFloor: 15),
        DungeonInfo(id: 39, name: "Hidden Highland", maxFloor: 8),
        DungeonInfo(id: 40, name: "Temporal Tower", maxFloor: 13),
        DungeonInfo(id: 41, name: "Temporal Spire", maxFloor: 10),
        DungeonInfo(id: 44, name: "Mystifying Forest", maxFloor: 13),
        DungeonInfo(id: 46, name: "Blizzard Island", maxFloor: 20),
        DungeonInfo(id: 47, name: "Crevice Cave", maxFloor: 10),
        DungeonInfo(id: 48, name: "Lower Crevice Cave", maxFloor: 4),
        DungeonInfo(id: 50, name: "Surrounded Sea", maxFloor: 19),
        DungeonInfo(id: 51, name: "Miracle Sea", maxFloor: 18),
        DungeonInfo(id: 52, name: "Deep Miracle Sea", maxFloor: 4),
        DungeonInfo(id: 54, name: "Aegis Cave", maxFloor: 5),
        DungeonInfo(id: 62, name: "Mt. Travail", maxFloor: 19),
        DungeonInfo(id: 63, name: "The Nightmare", maxFloor: 17),
        DungeonInfo(id: 64, name: "Spacial Rift", maxFloor: 15),
        DungeonInfo(id: 65, name: "Deep Spacial Rift", maxFloor: 9),
        DungeonInfo(id: 67, name: "Dark Crater", maxFloor: 15),
        DungeonInfo(id: 68, name: "Deep Dark Crater", maxFloor: 14),
        DungeonInfo(id: 70, name: "Concealed Ruins", maxFloor: 29),
        DungeonInfo(id: 72, name: "Marine Resort", maxFloor: 19),
        DungeonInfo(id: 73, name: "Bottomless Sea", maxFloor: 49),
        DungeonInfo(id: 74, name: "Shimmer Desert", maxFloor: 9),
        DungeonInfo(id: 75, name: "Mt. Avalanche", maxFloor: 19),
        DungeonInfo(id: 76, name: "Giant Volcano", maxFloor: 19),
        DungeonInfo(id: 77, name: "World Abyss", maxFloor: 29),
        DungeonInfo(id: 78, name: "Sky Stairway", maxFloor: 49),
        DungeonInfo(id: 79, name: "Mystery Jungle", maxFloor: 29),
        DungeonInfo(id: 80, name: "Serenity River", maxFloor: 7),
        DungeonInfo(id: 81, name: "Landslide Cave", maxFloor: 12),
        DungeonInfo(id: 82, name: "Lush Prairie", maxFloor: 5),
        DungeonInfo(id: 83, name: "Tiny Meadow", maxFloor: 4),
        DungeonInfo(id: 84, name: "Labyrinth Cave", maxFloor: 10),
        DungeonInfo(id: 85, name: "Oran Forest", maxFloor: 4),
        DungeonInfo(id: 86, name: "Lake Afar", maxFloor: 24),
        DungeonInfo(id: 87, name: "Happy Outlook", maxFloor: 19),
        DungeonInfo(id: 88, name: "Mt. Mistral", maxFloor: 19),
        DungeonInfo(id: 89, name: "Shimmer Hill", maxFloor: 17),
        DungeonInfo(id: 90, name: "Lost Wilderness", maxFloor: 17),
        DungeonInfo(id: 91, name: "Midnight Forest", maxFloor: 24),
        DungeonInfo(id: 92, name: "Zero Isle North", maxFloor: 75),
        DungeonInfo(id: 93, name: "Zero Isle East", maxFloor: 40),
        DungeonInfo(id: 94, name: "Zero Isle West", maxFloor: 40),
        DungeonInfo(id: 95, name: "Zero Isle South", maxFloor: 99),
        DungeonInfo(id: 96, name: "Zero Isle Center", maxFloor: 50),
        DungeonInfo(id: 97, name: "Destiny Tower", maxFloor: 99),
        DungeonInfo(id: 99, name: "Oblivion Forest", maxFloor: 15),
        DungeonInfo(id: 100, name: "Treacherous Waters", maxFloor: 24),
        DungeonInfo(id: 101, name: "Southeastern Islands", maxFloor: 25),
        DungeonInfo(id: 102, name: "Inferno Cave", maxFloor: 29),
        DungeonInfo(id: 103, name: "Star Cave", maxFloor: 14)
    ]

    static let pokemon: [NamedID] = [
        NamedID(id: 1, name: "Bulbasaur"), NamedID(id: 2, name: "Ivysaur"), NamedID(id: 3, name: "Venusaur"),
        NamedID(id: 4, name: "Charmander"), NamedID(id: 5, name: "Charmeleon"), NamedID(id: 6, name: "Charizard"),
        NamedID(id: 7, name: "Squirtle"), NamedID(id: 8, name: "Wartortle"), NamedID(id: 9, name: "Blastoise"),
        NamedID(id: 10, name: "Caterpie"), NamedID(id: 12, name: "Butterfree"), NamedID(id: 16, name: "Pidgey"),
        NamedID(id: 25, name: "Pikachu"), NamedID(id: 26, name: "Raichu"), NamedID(id: 37, name: "Vulpix"),
        NamedID(id: 38, name: "Ninetales"), NamedID(id: 39, name: "Jigglypuff"), NamedID(id: 40, name: "Wigglytuff"),
        NamedID(id: 52, name: "Meowth"), NamedID(id: 54, name: "Psyduck"), NamedID(id: 58, name: "Growlithe"),
        NamedID(id: 59, name: "Arcanine"), NamedID(id: 63, name: "Abra"), NamedID(id: 65, name: "Alakazam"),
        NamedID(id: 66, name: "Machop"), NamedID(id: 74, name: "Geodude"), NamedID(id: 92, name: "Gastly"),
        NamedID(id: 94, name: "Gengar"), NamedID(id: 104, name: "Cubone"), NamedID(id: 113, name: "Chansey"),
        NamedID(id: 115, name: "Kangaskhan"), NamedID(id: 123, name: "Scyther"), NamedID(id: 131, name: "Lapras"),
        NamedID(id: 132, name: "Ditto"), NamedID(id: 133, name: "Eevee"), NamedID(id: 134, name: "Vaporeon"),
        NamedID(id: 135, name: "Jolteon"), NamedID(id: 136, name: "Flareon"), NamedID(id: 143, name: "Snorlax"),
        NamedID(id: 144, name: "Articuno"), NamedID(id: 145, name: "Zapdos"), NamedID(id: 146, name: "Moltres"),
        NamedID(id: 147, name: "Dratini"), NamedID(id: 149, name: "Dragonite"), NamedID(id: 150, name: "Mewtwo"),
        NamedID(id: 151, name: "Mew"), NamedID(id: 152, name: "Chikorita"), NamedID(id: 155, name: "Cyndaquil"),
        NamedID(id: 158, name: "Totodile"), NamedID(id: 172, name: "Pichu"), NamedID(id: 175, name: "Togepi"),
        NamedID(id: 179, name: "Mareep"), NamedID(id: 183, name: "Marill"), NamedID(id: 196, name: "Espeon"),
        NamedID(id: 197, name: "Umbreon"), NamedID(id: 212, name: "Scizor"), NamedID(id: 214, name: "Heracross"),
        NamedID(id: 215, name: "Sneasel"), NamedID(id: 216, name: "Teddiursa"), NamedID(id: 228, name: "Houndour"),
        NamedID(id: 231, name: "Phanpy"), NamedID(id: 243, name: "Raikou"), NamedID(id: 244, name: "Entei"),
        NamedID(id: 245, name: "Suicune"), NamedID(id: 246, name: "Larvitar"), NamedID(id: 248, name: "Tyranitar"),
        NamedID(id: 249, name: "Lugia"), NamedID(id: 250, name: "Ho-Oh"), NamedID(id: 251, name: "Celebi"),
        NamedID(id: 252, name: "Treecko"), NamedID(id: 255, name: "Torchic"), NamedID(id: 258, name: "Mudkip"),
        NamedID(id: 261, name: "Poochyena"), NamedID(id: 280, name: "Ralts"), NamedID(id: 282, name: "Gardevoir"),
        NamedID(id: 300, name: "Skitty"), NamedID(id: 302, name: "Sableye"), NamedID(id: 303, name: "Mawile"),
        NamedID(id: 304, name: "Aron"), NamedID(id: 309, name: "Electrike"), NamedID(id: 328, name: "Trapinch"),
        NamedID(id: 330, name: "Flygon"), NamedID(id: 333, name: "Swablu"), NamedID(id: 355, name: "Duskull"),
        NamedID(id: 359, name: "Absol"), NamedID(id: 361, name: "Snorunt"), NamedID(id: 371, name: "Bagon"),
        NamedID(id: 373, name: "Salamence"), NamedID(id: 374, name: "Beldum"), NamedID(id: 376, name: "Metagross"),
        NamedID(id: 377, name: "Regirock"), NamedID(id: 378, name: "Regice"), NamedID(id: 379, name: "Registeel"),
        NamedID(id: 380, name: "Latias"), NamedID(id: 381, name: "Latios"), NamedID(id: 382, name: "Kyogre"),
        NamedID(id: 383, name: "Groudon"), NamedID(id: 384, name: "Rayquaza"), NamedID(id: 385, name: "Jirachi"),
        NamedID(id: 386, name: "Deoxys"), NamedID(id: 387, name: "Turtwig"), NamedID(id: 390, name: "Chimchar"),
        NamedID(id: 393, name: "Piplup"), NamedID(id: 396, name: "Starly"), NamedID(id: 403, name: "Shinx"),
        NamedID(id: 405, name: "Luxray"), NamedID(id: 418, name: "Buizel"), NamedID(id: 427, name: "Buneary"),
        NamedID(id: 443, name: "Gible"), NamedID(id: 445, name: "Garchomp"), NamedID(id: 446, name: "Munchlax"),
        NamedID(id: 447, name: "Riolu"), NamedID(id: 448, name: "Lucario"), NamedID(id: 453, name: "Croagunk"),
        NamedID(id: 461, name: "Weavile"), NamedID(id: 470, name: "Leafeon"), NamedID(id: 471, name: "Glaceon"),
        NamedID(id: 475, name: "Gallade"), NamedID(id: 477, name: "Dusknoir"), NamedID(id: 478, name: "Froslass"),
        NamedID(id: 479, name: "Rotom"), NamedID(id: 480, name: "Uxie"), NamedID(id: 481, name: "Mesprit"),
        NamedID(id: 482, name: "Azelf"), NamedID(id: 483, name: "Dialga"), NamedID(id: 484, name: "Palkia"),
        NamedID(id: 485, name: "Heatran"), NamedID(id: 486, name: "Regigigas"), NamedID(id: 487, name: "Giratina"),
        NamedID(id: 488, name: "Cresselia"), NamedID(id: 489, name: "Phione"), NamedID(id: 490, name: "Manaphy"),
        NamedID(id: 491, name: "Darkrai"), NamedID(id: 492, name: "Shaymin"), NamedID(id: 493, name: "Arceus")
    ]

    static let items: [NamedID] = [
        // Seeds & Berries
        NamedID(id: 86, name: "Reviver Seed"), NamedID(id: 99, name: "Golden Seed"),
        NamedID(id: 103, name: "Joy Seed"), NamedID(id: 100, name: "Vile Seed"),
        NamedID(id: 98, name: "Violent Seed"), NamedID(id: 96, name: "Pure Seed"),
        NamedID(id: 88, name: "Eyedrop Seed"), NamedID(id: 92, name: "Quick Seed"),
        NamedID(id: 106, name: "Life Seed"), NamedID(id: 109, name: "Sitrus Berry"),
        NamedID(id: 75, name: "Oran Berry"), NamedID(id: 80, name: "Pecha Berry"),
        // Drinks & Food
        NamedID(id: 112, name: "Ginseng"), NamedID(id: 110, name: "Protein"),
        NamedID(id: 111, name: "Calcium"), NamedID(id: 113, name: "Iron"),
        NamedID(id: 115, name: "Zinc"), NamedID(id: 136, name: "Nectar"),
        NamedID(id: 70, name: "Apple"), NamedID(id: 71, name: "Big Apple"),
        NamedID(id: 73, name: "Golden Apple"), NamedID(id: 74, name: "Huge Apple"),
        // Gummis
        NamedID(id: 133, name: "Wonder Gummi"), NamedID(id: 118, name: "White Gummi"),
        NamedID(id: 119, name: "Red Gummi"), NamedID(id: 120, name: "Blue Gummi"),
        NamedID(id: 121, name: "Grass Gummi"), NamedID(id: 122, name: "Yellow Gummi"),
        NamedID(id: 123, name: "Clear Gummi"), NamedID(id: 124, name: "Orange Gummi"),
        NamedID(id: 125, name: "Pink Gummi"), NamedID(id: 126, name: "Brown Gummi"),
        NamedID(id: 127, name: "Sky Gummi"), NamedID(id: 128, name: "Gold Gummi"),
        NamedID(id: 129, name: "Green Gummi"), NamedID(id: 130, name: "Gray Gummi"),
        NamedID(id: 131, name: "Purple Gummi"), NamedID(id: 132, name: "Royal Gummi"),
        NamedID(id: 134, name: "Black Gummi"), NamedID(id: 135, name: "Silver Gummi"),
        // Held Items & Evolution / Legendary Unlocks
        NamedID(id: 448, name: "Friend Bow"), NamedID(id: 443, name: "Golden Mask"),
        NamedID(id: 438, name: "Amber Tear"), NamedID(id: 356, name: "Secret Slab"),
        NamedID(id: 357, name: "Mystery Part"), NamedID(id: 25, name: "X-Ray Specs"),
        NamedID(id: 23, name: "Goggle Specs"), NamedID(id: 16, name: "Mobile Scarf"),
        NamedID(id: 26, name: "Tight Belt"), NamedID(id: 11, name: "Pass Scarf"),
        NamedID(id: 35, name: "Space Globe"), NamedID(id: 36, name: "Miracle Chest"),
        NamedID(id: 37, name: "Wonder Chest"), NamedID(id: 137, name: "Link Cable"),
        NamedID(id: 141, name: "Sun Ribbon"), NamedID(id: 142, name: "Lunar Ribbon"),
        // Orbs & Key
        NamedID(id: 174, name: "Escape Orb"), NamedID(id: 184, name: "Cleanse Orb"),
        NamedID(id: 204, name: "Luminous Orb"), NamedID(id: 218, name: "Trawl Orb"),
        NamedID(id: 208, name: "Foe-Hold Orb"), NamedID(id: 210, name: "Foe-Seal Orb"),
        NamedID(id: 182, name: "Key")
    ]
}

