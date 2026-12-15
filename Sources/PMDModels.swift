import Foundation

enum GameRegion: String, CaseIterable, Identifiable {
    case usa = "C2SE"
    case europe = "C2SP"
    case japan = "C2SJ"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .usa: return "USA / Australia (C2SE)"
        case .europe: return "Europe / Multi-5 (C2SP)"
        case .japan: return "Japan (C2SJ)"
        }
    }

    var shortNote: String {
        switch self {
        case .usa: return "NTSC-U English build"
        case .europe: return "PAL English/FR/DE/IT/ES build"
        case .japan: return "NTSC-J Japanese build"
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

struct PMDGameData {
    static let dungeons: [NamedID] = [
        NamedID(id: 1, name: "Beach Cave"),
        NamedID(id: 3, name: "Drenched Bluff"),
        NamedID(id: 4, name: "Mt. Bristle"),
        NamedID(id: 6, name: "Waterfall Cave"),
        NamedID(id: 7, name: "Apple Woods"),
        NamedID(id: 8, name: "Craggy Coast"),
        NamedID(id: 10, name: "Mt. Horn"),
        NamedID(id: 12, name: "Foggy Forest"),
        NamedID(id: 14, name: "Steam Cave"),
        NamedID(id: 17, name: "Amp Plains"),
        NamedID(id: 20, name: "Northern Desert"),
        NamedID(id: 21, name: "Quicksand Cave"),
        NamedID(id: 24, name: "Crystal Cave"),
        NamedID(id: 25, name: "Crystal Crossing"),
        NamedID(id: 27, name: "Chasm Cave"),
        NamedID(id: 28, name: "Dark Hill"),
        NamedID(id: 29, name: "Sealed Ruin"),
        NamedID(id: 32, name: "Dusk Forest"),
        NamedID(id: 33, name: "Deep Dusk Forest"),
        NamedID(id: 34, name: "Treeshroud Forest"),
        NamedID(id: 35, name: "Brine Cave"),
        NamedID(id: 38, name: "Hidden Land"),
        NamedID(id: 40, name: "Temporal Tower"),
        NamedID(id: 44, name: "Mystifying Forest"),
        NamedID(id: 46, name: "Blizzard Island"),
        NamedID(id: 47, name: "Crevice Cave"),
        NamedID(id: 50, name: "Surrounded Sea"),
        NamedID(id: 51, name: "Miracle Sea"),
        NamedID(id: 54, name: "Aegis Cave"),
        NamedID(id: 62, name: "Mt. Travail"),
        NamedID(id: 63, name: "The Nightmare"),
        NamedID(id: 64, name: "Spacial Rift"),
        NamedID(id: 67, name: "Dark Crater"),
        NamedID(id: 70, name: "Concealed Ruins"),
        NamedID(id: 72, name: "Marine Resort"),
        NamedID(id: 73, name: "Bottomless Sea"),
        NamedID(id: 74, name: "Shimmer Desert"),
        NamedID(id: 75, name: "Mt. Avalanche"),
        NamedID(id: 76, name: "Giant Volcano"),
        NamedID(id: 77, name: "World Abyss"),
        NamedID(id: 78, name: "Sky Stairway"),
        NamedID(id: 79, name: "Mystery Jungle"),
        NamedID(id: 87, name: "Zero Isle North"),
        NamedID(id: 88, name: "Zero Isle East"),
        NamedID(id: 89, name: "Zero Isle West"),
        NamedID(id: 90, name: "Zero Isle South"),
        NamedID(id: 91, name: "Zero Isle Center"),
        NamedID(id: 92, name: "Destiny Tower"),
        NamedID(id: 99, name: "Star Cave")
    ]

    static let pokemon: [NamedID] = [
        NamedID(id: 1, name: "Bulbasaur"),
        NamedID(id: 4, name: "Charmander"),
        NamedID(id: 7, name: "Squirtle"),
        NamedID(id: 25, name: "Pikachu"),
        NamedID(id: 37, name: "Vulpix"),
        NamedID(id: 52, name: "Meowth"),
        NamedID(id: 54, name: "Psyduck"),
        NamedID(id: 133, name: "Eevee"),
        NamedID(id: 152, name: "Chikorita"),
        NamedID(id: 155, name: "Cyndaquil"),
        NamedID(id: 158, name: "Totodile"),
        NamedID(id: 252, name: "Treecko"),
        NamedID(id: 255, name: "Torchic"),
        NamedID(id: 258, name: "Mudkip"),
        NamedID(id: 280, name: "Ralts"),
        NamedID(id: 300, name: "Skitty"),
        NamedID(id: 385, name: "Jirachi"),
        NamedID(id: 387, name: "Turtwig"),
        NamedID(id: 390, name: "Chimchar"),
        NamedID(id: 393, name: "Piplup"),
        NamedID(id: 403, name: "Shinx"),
        NamedID(id: 447, name: "Riolu"),
        NamedID(id: 492, name: "Shaymin")
    ]

    static let items: [NamedID] = [
        NamedID(id: 70, name: "Apple"),
        NamedID(id: 71, name: "Big Apple"),
        NamedID(id: 73, name: "Golden Apple"),
        NamedID(id: 86, name: "Reviver Seed"),
        NamedID(id: 99, name: "Golden Seed"),
        NamedID(id: 100, name: "Vile Seed"),
        NamedID(id: 103, name: "Joy Seed"),
        NamedID(id: 112, name: "Ginseng"),
        NamedID(id: 119, name: "Blue Gummi"),
        NamedID(id: 120, name: "Clear Gummi"),
        NamedID(id: 133, name: "Wonder Gummi"),
        NamedID(id: 136, name: "Nectar"),
        NamedID(id: 174, name: "Escape Orb"),
        NamedID(id: 184, name: "Cleanse Orb"),
        NamedID(id: 204, name: "Luminous Orb"),
        NamedID(id: 218, name: "Trawl Orb"),
        NamedID(id: 356, name: "Secret Slab"),
        NamedID(id: 357, name: "Mystery Part"),
        NamedID(id: 438, name: "Amber Tear"),
        NamedID(id: 443, name: "Golden Mask"),
        NamedID(id: 448, name: "Friend Bow")
    ]
}
