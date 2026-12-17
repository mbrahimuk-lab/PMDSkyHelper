import SwiftUI

struct QuizQuestion: Identifiable {
    let id: Int
    let prompt: String
    let options: [(text: String, naturePoints: [String: Int])]
}

struct EvolutionRule: Identifiable {
    let id: Int
    let baseName: String
    let evolvedName: String
    let requirement: String
}

struct MechanicGuideEntry: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let summary: String
    let details: String
    let relatedLinks: [String]
}

struct StoryChapterGuide: Identifiable, Hashable {
    let id: Int
    let act: String
    let chapter: String
    let title: String
    let dungeon: String
    let bossName: String
    let bossDexID: Int
    let summary: String
    let walkthroughBody: String
    let bossTactics: String
    let relatedArticles: [String]
}

struct PMDExtraData {
    static let quizQuestions: [QuizQuestion] = [
        QuizQuestion(id: 1, prompt: "A test is coming up. How do you study?", options: [
            ("Study hard every day ahead of time.", ["Hardy": 2, "Docile": 1]),
            ("Cram at the very last second!", ["Hasty": 2, "Impish": 1]),
            ("Forget about it and go play instead.", ["Naive": 2, "Quirky": 1])
        ]),
        QuizQuestion(id: 2, prompt: "You find a wallet on the side of the road!", options: [
            ("Turn it in to the police right away.", ["Docile": 2, "Calm": 1]),
            ("Yay! Free money! ...Wait, no, turn it in.", ["Jolly": 2, "Naive": 1]),
            ("Check if anyone is watching first.", ["Sassy": 2, "Timid": 1])
        ]),
        QuizQuestion(id: 3, prompt: "You're about to buy the last item in a shop when someone else reaches for it!", options: [
            ("Let them have it—no big deal.", ["Calm": 2, "Relaxed": 1]),
            ("Grab it first! I saw it first!", ["Brave": 2, "Sassy": 1]),
            ("Suggest rock-paper-scissors to decide.", ["Jolly": 1, "Quirky": 2])
        ]),
        QuizQuestion(id: 4, prompt: "You're in a haunted house and hear a strange noise behind you!", options: [
            ("Charge toward the noise to check it out!", ["Brave": 2, "Bold": 1]),
            ("Freeze in place and break into a cold sweat.", ["Timid": 2, "Lonely": 1]),
            ("Assume it's just the wind and keep walking.", ["Quiet": 2, "Relaxed": 1])
        ]),
        QuizQuestion(id: 5, prompt: "A friend is upset and venting to you. What do you do?", options: [
            ("Listen quietly and nod along.", ["Quiet": 2, "Calm": 1]),
            ("Crack jokes to cheer them up!", ["Jolly": 2, "Impish": 1]),
            ("Give them honest, direct advice.", ["Bold": 2, "Rash": 1])
        ]),
        QuizQuestion(id: 6, prompt: "It's a sunny Sunday with zero plans. What sounds best?", options: [
            ("Take a long nap in a warm spot.", ["Relaxed": 2, "Quiet": 1]),
            ("Head outside for an adventure!", ["Hasty": 2, "Brave": 1]),
            ("Hang out with a big group of friends.", ["Lonely": 2, "Jolly": 1])
        ])
    ]

    static let evolutions: [EvolutionRule] = [
        EvolutionRule(id: 447, baseName: "Riolu", evolvedName: "Lucario", requirement: "2★ IQ (200+ IQ) + Sun Ribbon at Luminous Spring (Post-Darkrai + Marine Resort for Hero/Partner)"),
        EvolutionRule(id: 133, baseName: "Eevee", evolvedName: "Espeon / Umbreon / Leafeon / Glaceon", requirement: "2★ IQ + Sun Ribbon (Espeon) / Lunar Ribbon (Umbreon) / Moss Rock (Leafeon) / Frozen Rock (Glaceon)"),
        EvolutionRule(id: 25, baseName: "Pikachu", evolvedName: "Raichu", requirement: "Thunderstone at Luminous Spring"),
        EvolutionRule(id: 37, baseName: "Vulpix", evolvedName: "Ninetales", requirement: "Fire Stone at Luminous Spring"),
        EvolutionRule(id: 403, baseName: "Shinx", evolvedName: "Luxio → Luxray", requirement: "Lv. 15 → Lv. 30 at Luminous Spring"),
        EvolutionRule(id: 231, baseName: "Phanpy", evolvedName: "Donphan", requirement: "Lv. 25 at Luminous Spring"),
        EvolutionRule(id: 300, baseName: "Skitty", evolvedName: "Delcatty", requirement: "Moon Stone at Luminous Spring"),
        EvolutionRule(id: 446, baseName: "Munchlax", evolvedName: "Snorlax", requirement: "2★ IQ (200+ IQ) at Luminous Spring"),
        EvolutionRule(id: 64, baseName: "Kadabra / Haunter / Machoke / Graveler", evolvedName: "Alakazam / Gengar / Machamp / Golem", requirement: "Link Cable at Luminous Spring"),
        EvolutionRule(id: 215, baseName: "Sneasel", evolvedName: "Weavile", requirement: "Razor Claw at Luminous Spring"),
        EvolutionRule(id: 207, baseName: "Gligar", evolvedName: "Gliscor", requirement: "Razor Fang at Luminous Spring"),
        EvolutionRule(id: 176, baseName: "Togetic", evolvedName: "Togekiss", requirement: "Shiny Stone at Luminous Spring"),
        EvolutionRule(id: 233, baseName: "Porygon2", evolvedName: "Porygon-Z", requirement: "Dubious Disc + Link Cable at Luminous Spring"),
        EvolutionRule(id: 349, baseName: "Feebas", evolvedName: "Milotic", requirement: "Beauty Scarf at Luminous Spring"),
        EvolutionRule(id: 315, baseName: "Roselia", evolvedName: "Roserade", requirement: "Shiny Stone at Luminous Spring")
    ]

    static let mechanicGuides: [MechanicGuideEntry] = [
        MechanicGuideEntry(
            id: "spinda-cafe",
            title: "Spinda’s Café, Drinks & Recycle Shop",
            icon: "cup.and.saucer.fill",
            summary: "Turn Gummis into huge IQ + stat boosts and recycle spare items for Prize Tickets.",
            details: "Always blend Gummis at Spinda’s Juice Bar instead of eating them raw in dungeons. Blended Gummis grant extra IQ plus permanent HP/Atk/Def/SpA/SpD boosts, and can trigger a 'Feel the Miracle!' jackpot for +3–4 random stats or unlock a hidden dungeon.\n\nAt Wynaut’s Recycle Shop, trade unwanted items for Escape Orbs, Reviver Seeds, and Prize Tickets. Higher Recycle tiers unlock Golden/Prism Tickets for Joy Seeds, Golden Seeds, and rare exclusive items.",
            relatedLinks: ["Wonder Gummi", "Blue Gummi", "Golden Seed"]
        ),
        MechanicGuideEntry(
            id: "monster-houses",
            title: "Monster Houses & Kecleon Shops",
            icon: "exclamationmark.triangle.fill",
            summary: "Survive room ambushes cleanly and never trigger an accidental Kecleon heist.",
            details: "When stepping into a Monster House, retreat into the corridor immediately so enemies fight you one-by-one, or use a Foe-Hold Orb / Petrify Orb / Spurn Orb on Turn 1. Carrying a Pure Seed warps you straight to the stairs room.\n\nFor Kecleon Shops: always pay BEFORE leaving the carpet. Never use a Trawl Orb on a floor with a Kecleon Shop—pulling shop merchandise off the carpet instantly turns Level 99 double-speed Kecleon hostile!",
            relatedLinks: ["Foe-Hold & Cleanse Orbs", "Pure Seed", "Escape, Luminous & Trawl Orbs"]
        ),
        MechanicGuideEntry(
            id: "secret-slab-treasures",
            title: "Secret Slab Legendaries & Seven Treasures",
            icon: "sparkles",
            summary: "Carry Secret Slab or Mystery Part in your Treasure Bag to spawn hidden legendaries.",
            details: "Keep Secret Slab or Mystery Part inside your Treasure Bag (not Kangaskhan Storage) to spawn rare legendaries:\n• Mew — Mystery Jungle (3F–30F)\n• Celebi — Mystifying Forest (10F)\n• Lugia — Surrounded Sea (B18F)\n• Ho-Oh — Mt. Mistral (19F)\n• Latias — Happy Outlook (B19F) / Spacial Rift (B10F)\n• Latios — Midnight Forest (B24F) / Deep Spacial Rift (B5F)\n• Darkrai — Crevice Cave / Miracle Sea / Mt. Travail / Spacial Rift\n• Deoxys — Shimmer Hill (17F)\n\nEach Seven Treasures guardian dungeon drops a musical instrument (+15% recruitment to matching types when carried).",
            relatedLinks: ["Secret Slab & Mystery Part", "Mystifying Forest", "Spacial Rift"]
        ),
        MechanicGuideEntry(
            id: "hero-evolution",
            title: "Unlocking Hero & Partner Evolution",
            icon: "arrow.up.circle.fill",
            summary: "Why Luminous Spring initially refuses your Hero and Partner—and how to unlock it.",
            details: "Recruited teammates can evolve at Luminous Spring as soon as you graduate from Wigglytuff’s Guild (Ch. 21). However, your Hero and Partner remain locked by the distortion of space until you:\n1. Defeat Darkrai at Dark Crater (Ch. 27).\n2. Wait several in-game days until Manaphy returns and joins your team.\n3. Unlock Marine Resort (Ch. 28) via Manaphy.\n\nOnce Marine Resort is unlocked, both Hero and Partner can evolve at Luminous Spring normally.",
            relatedLinks: ["Dark Crater", "Marine Resort", "Manaphy"]
        ),
        MechanicGuideEntry(
            id: "traps-links",
            title: "Move Linking, Belly & Dungeon Traps",
            icon: "link",
            summary: "Stack linked combos for boss melts while protecting your bag from Sticky & PP-Zero traps.",
            details: "Visit Electivire Link Shop to link 2–4 moves together (e.g., Screech + Attack, Agility + Room Clear, or Focus Energy + Multi-Hit). Linked moves fire in one turn at extra Belly cost—pack Big Apples and Max Elixirs for long runs.\n\nWatch for common run-ending traps:\n• Sticky Trap: glues a random bag item—carry a Cleanse Orb.\n• PP-Zero Trap: drains one move to 0 PP—keep a Max Elixir handy.\n• Grudge Trap: makes enemies on the floor deal extra damage after KOs.\n• Pitfall Trap: drops you to the next floor (or knocks out teammates!). Equip Goggle Specs or eat an Eyedrop Seed to reveal all traps.",
            relatedLinks: ["Cleanse Orb", "Max Elixir", "Goggle Specs"]
        ),
        MechanicGuideEntry(
            id: "recruit-math",
            title: "Recruitment Formula & Rank Tips",
            icon: "heart.circle.fill",
            summary: "How leader level, Golden Mask, Friend Bow, and Fast Friend stack in Explorers of Sky.",
            details: "To recruit a wild Pokémon, your Team Leader must deliver the final blow from an adjacent tile while you have room in your 4-member party (and body size ≤ 4★). Total odds = Base Rate + Leader Level Bonus (up to +24% at Lv. 90+) + Held Item (+24% Golden Mask / Amber Tear, or +10% Friend Bow) + Matching Seven-Treasure Instrument (+15%) + Fast Friend IQ Skill (+1%).\n\nTip: Kecleon has a -33.9% base rate, so you need Lv. 90+ (+24%) AND a Golden Mask or Amber Tear (+24%) plus Fast Friend (+1%) to reach a ~15% shot!",
            relatedLinks: ["Golden Mask / Amber Tear", "Friend Bow", "Zero Isle North / East / West"]
        )
    ]

    static let fullWalkthrough: [StoryChapterGuide] = [
        // MAIN STORY (CHAPTERS 1-20)
        StoryChapterGuide(
            id: 1, act: "Main Story", chapter: "Chapter 1", title: "A Storm at Sea",
            dungeon: "Beach Cave (B1F–B4F + Pit)", bossName: "Koffing & Zubat", bossDexID: 109,
            summary: "Wash ashore on the beach, meet your partner, and recover the stolen Relic Fragment.",
            walkthroughBody: "After waking up on the beach as a Pokémon with no memories, you meet your timid partner who dreams of joining Wigglytuff's Guild. Team Skull's Koffing and Zubat ambush your partner and steal their prized Relic Fragment. Descend through the 4 floors of Beach Cave to reach Beach Cave Pit and confront them.",
            bossTactics: "Focus down Zubat first (it has lower HP and uses Supersonic/Leech Life), then finish Koffing while watching out for Poison Gas.",
            relatedArticles: ["Oran Berry", "Pikachu", "Riolu"]
        ),
        StoryChapterGuide(
            id: 2, act: "Main Story", chapter: "Chapter 2", title: "The New Guild Recruits",
            dungeon: "Drenched Bluff (B1F–B6F)", bossName: "None (Rescue Mission)", bossDexID: 325,
            summary: "Join Wigglytuff's Guild and complete your first official job rescuing Spoink's pearl.",
            walkthroughBody: "Chatot introduces you to the Guild crew—Bidoof, Sunflora, Loudred, Diglett, Dugtrio, Chimecho, and Croagunk. Your first assignment sends you to Drenched Bluff to retrieve Spoink's lost pearl from B6F.",
            bossTactics: "No boss at the end, but Shellos and Lileep can stall you. Collect every Oran Berry and Apple you find.",
            relatedArticles: ["Oran Berry", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 3, act: "Main Story", chapter: "Chapter 3", title: "The Scream",
            dungeon: "Mt. Bristle (1F–9F + Peak)", bossName: "Drowzee", bossDexID: 96,
            summary: "Unlock Treasure Town's shops and capture the outlaw Drowzee to save Azurill.",
            walkthroughBody: "Treasure Town opens up, giving you access to Kecleon Market, Duskull Bank, Kangaskhan Storage, and Electivire Link Shop. After Azurill is kidnapped, climb Mt. Bristle's 9 floors to rescue him from Drowzee.",
            bossTactics: "Drowzee uses Confusion and Disable. Throw a Sleep Seed or X-Eye Seed on Turn 1 and unload linked moves.",
            relatedArticles: ["Sleep Seed & X-Eye Seed", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 4, act: "Main Story", chapter: "Chapter 4", title: "The Gatekeepers",
            dungeon: "Waterfall Cave (B1F–B8F)", bossName: "None (Story Puzzle)", bossDexID: 399,
            summary: "Complete Sentry Duty, explore behind the waterfall, and unlock Special Episode 1.",
            walkthroughBody: "After taking a shift at Loudred's Sentry Duty mini-game, you and your partner investigate the giant waterfall outside the Guild and discover a hidden cavern.",
            bossTactics: "Watch out for Water/Ground types like Barboach and Wooper. Clearing this chapter unlocks Special Episode 1: Bidoof's Wish on the title screen!",
            relatedArticles: ["Special Episode 1: Bidoof's Wish", "Oran Berry"]
        ),
        StoryChapterGuide(
            id: 5, act: "Main Story", chapter: "Chapter 5", title: "The First Official Exploration",
            dungeon: "Apple Woods (1F–12F)", bossName: "None (Team Skull Event)", bossDexID: 434,
            summary: "Search Apple Woods for Perfect Apples before Team Skull sabotages the Guild's dinner.",
            walkthroughBody: "Team Skull officially joins the Guild just to sabotage your mission. You must traverse 12 floors of Apple Woods to find Perfect Apples for Guildmaster Wigglytuff.",
            bossTactics: "Apple Woods is packed with Bug and Grass Gummis—stock up before reaching the clearing on 12F.",
            relatedArticles: ["Type Gummis (17 Colors)", "Blue Gummi"]
        ),
        StoryChapterGuide(
            id: 6, act: "Main Story", chapter: "Chapter 6", title: "Team Skull",
            dungeon: "Craggy Coast → Mt. Horn (14F)", bossName: "None (Expedition Prep)", bossDexID: 40,
            summary: "Travel through Craggy Coast, Side Path, and Mt. Horn toward the Guild's Base Camp.",
            walkthroughBody: "Wigglytuff selects the expedition team! You travel through Craggy Coast (9F) and climb Mt. Horn (14F) to reach the mountain base camp.",
            bossTactics: "Use the Kangaskhan Rock between dungeons to deposit valuable items and save your progress.",
            relatedArticles: ["Escape, Luminous & Trawl Orbs"]
        ),
        StoryChapterGuide(
            id: 7, act: "Main Story", chapter: "Chapter 7", title: "The Guild's Big Expedition",
            dungeon: "Foggy Forest (11F) → Steam Cave (15F)", bossName: "Groudon (Illusion)", bossDexID: 383,
            summary: "Unveil Fogbound Lake and defeat Uxie's Groudon illusion guarding the Time Gear.",
            walkthroughBody: "Exploring Foggy Forest leads your team to the hidden Steam Cave. At the summit, Groudon attacks—only to be revealed as an illusion projected by Uxie to protect the Fogbound Lake Time Gear.",
            bossTactics: "Water and Grass moves deal 1.4× damage to Groudon. Throw a Sleep Seed or Vile Seed immediately. Unlocks Special Episode 2: Igglybuff the Prodigy!",
            relatedArticles: ["Special Episode 2: Igglybuff the Prodigy", "Vile Seed"]
        ),
        StoryChapterGuide(
            id: 8, act: "Main Story", chapter: "Chapter 8", title: "Groudon's Heart",
            dungeon: "Upper Steam Cave (7F + Peak)", bossName: "Uxie (Story Scene)", bossDexID: 480,
            summary: "Promise Uxie to keep Fogbound Lake a secret and return to Treasure Town.",
            walkthroughBody: "Following the battle at Steam Cave Peak, Uxie entrusts the secret of the Time Gear to the Guild before you return home.",
            bossTactics: "Visit Spinda's Café back in Treasure Town—it opens right around this point in the story!",
            relatedArticles: ["Wonder Gummi"]
        ),
        StoryChapterGuide(
            id: 9, act: "Main Story", chapter: "Chapter 9", title: "The Mystery of Fogbound Lake",
            dungeon: "Amp Plains (10F) → Far Amp Plains (9F)", bossName: "Luxray & Luxio Tribe", bossDexID: 405,
            summary: "Investigate Time Gear thefts and survive the ambush by Luxray and eight Luxio.",
            walkthroughBody: "News breaks that an unknown thief is stealing Time Gears across the world. Your investigation leads to Amp Plains, where Luxray and an entire pack of Luxio mistake you for intruders.",
            bossTactics: "Luxray + 8 Luxio can wipe an unprepared team with Discharge. Use a Foe-Hold Orb or Totter Orb on Turn 1 to disable the whole pack!",
            relatedArticles: ["Foe-Hold & Cleanse Orbs", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 10, act: "Main Story", chapter: "Chapter 10", title: "Dusknoir",
            dungeon: "Northern Desert (15F) → Quicksand Cave (20F)", bossName: "Mesprit", bossDexID: 481,
            summary: "Meet the famous explorer Dusknoir and rescue Mesprit from the Time Gear thief.",
            walkthroughBody: "The renowned explorer Dusknoir arrives in Treasure Town. Together you head through Northern Desert into Quicksand Cave, arriving just as Grovyle steals Mesprit's Time Gear.",
            bossTactics: "Mesprit battles you briefly out of panic—use status seeds and avoid sandstorm chip damage by packing Oran Berries.",
            relatedArticles: ["Special Episode 3: Today's \"Oh My Gosh\"", "Oran Berry"]
        ),
        StoryChapterGuide(
            id: 11, act: "Main Story", chapter: "Chapter 11", title: "Grovyle the Thief",
            dungeon: "Crystal Cave (11F) → Crystal Crossing (13F)", bossName: "Grovyle", bossDexID: 253,
            summary: "Solve the Crystal Cave color puzzle and confront Grovyle at Crystal Lake.",
            walkthroughBody: "To protect the final Time Gear guarded by Azelf, you solve the three-crystal puzzle in Crystal Cave (turn all three crystals Blue) and race into Crystal Crossing.",
            bossTactics: "Grovyle is fast and uses Leaf Blade and Agility. Lock him down with a Sleep Seed or X-Eye Seed immediately.",
            relatedArticles: ["Grovyle", "Sleep Seed & X-Eye Seed"]
        ),
        StoryChapterGuide(
            id: 12, act: "Main Story", chapter: "Chapter 12", title: "The Only Option",
            dungeon: "Treasure Town Story Arc", bossName: "None (Story Preparation)", bossDexID: 477,
            summary: "Dusknoir reveals Grovyle's identity as a criminal from the future and sets a trap.",
            walkthroughBody: "With four Time Gears stolen, Dusknoir explains that Grovyle comes from the future and plans to paralyze the planet. The town prepares a trap to capture Grovyle.",
            bossTactics: "Use this chapter break to link moves at Electivire's shop and store extra Reviver Seeds.",
            relatedArticles: ["Reviver Seed", "Violent Seed"]
        ),
        StoryChapterGuide(
            id: 13, act: "Main Story", chapter: "Chapter 13", title: "Dusknoir's Secret",
            dungeon: "Chasm Cave (8F) → Dark Hill (15F)", bossName: "None (Future Escape)", bossDexID: 477,
            summary: "Dusknoir betrays everyone and drags you and your partner into the paralyzed future!",
            walkthroughBody: "Just as Grovyle is captured, Dusknoir grabs you and your partner and leaps through a dimensional hole into a dark, frozen future world where time has stopped.",
            bossTactics: "Dark Hill is full of Ghost and Dark Pokémon (Gengar, Mismagius, Banette). Bring Max Elixirs because Grudge traps are common.",
            relatedArticles: ["Escape, Luminous & Trawl Orbs"]
        ),
        StoryChapterGuide(
            id: 14, act: "Main Story", chapter: "Chapter 14", title: "Into the Future",
            dungeon: "Sealed Ruin (8F) → Deep Sealed Ruin (6F)", bossName: "Spiritomb", bossDexID: 442,
            summary: "Escape Dusknoir's Sableye executioners, ally with Grovyle, and defeat Spiritomb.",
            walkthroughBody: "Grovyle rescues you from Dusknoir's Sableye squad and reveals the truth: Dusknoir is Primal Dialga's enforcer, and Grovyle is trying to restore Temporal Tower to save the future. Fight Spiritomb to free Celebi.",
            bossTactics: "Spiritomb has no type weaknesses in Gen 4 and spams Ominous Wind. Throw a Vile Seed + Sleep Seed on Turn 1.",
            relatedArticles: ["Vile Seed", "Grovyle"]
        ),
        StoryChapterGuide(
            id: 15, act: "Main Story", chapter: "Chapter 15", title: "The Secret of the Planet's Paralysis",
            dungeon: "Dusk Forest (8F) → Deep Dusk Forest (12F) → Treeshroud Forest (20F)", bossName: "None (Time-Stopped Climb)", bossDexID: 251,
            summary: "Learn why time stopped and race Shiny Celebi toward the Passage of Time.",
            walkthroughBody: "Grovyle joins your party! Together with Shiny Celebi, you cross Dusk Forest and the 20-floor Treeshroud Forest to reach the Passage of Time.",
            bossTactics: "Unlocks Special Episode 4: Here Comes Team Charm! upon returning to Treasure Town.",
            relatedArticles: ["Special Episode 4: Here Comes Team Charm!"]
        ),
        StoryChapterGuide(
            id: 16, act: "Main Story", chapter: "Chapter 16", title: "A New Dawn",
            dungeon: "Return to Treasure Town", bossName: "Primal Dialga (Cutscene)", bossDexID: 483,
            summary: "Shiny Celebi warps you, your partner, and Grovyle back to the present just in time.",
            walkthroughBody: "Primal Dialga and Dusknoir corner your team at the Passage of Time, but Shiny Celebi uses the last of her power to send you back to Treasure Town.",
            bossTactics: "Spend a few days doing jobs to level up to Lv. 38–45 before heading to Brine Cave.",
            relatedArticles: ["Golden Seed", "Joy Seed"]
        ),
        StoryChapterGuide(
            id: 17, act: "Main Story", chapter: "Chapter 17", title: "The Guild's Crew",
            dungeon: "Brine Cave (9F) → Lower Brine Cave (5F)", bossName: "Kabutops & Two Omastar", bossDexID: 141,
            summary: "Team up with Chatot to reach the Hidden Land ferry, defeating Kabutops & Omastar.",
            walkthroughBody: "Your Relic Fragment turns out to be the key to the Hidden Land! Chatot accompanies you through Brine Cave, taking a hit for you before you battle Kabutops and two Omastar.",
            bossTactics: "All three bosses are 1.96× weak to Grass and 1.4× weak to Electric/Fighting. Discharge or Razor Leaf clears them fast.",
            relatedArticles: ["Pikachu", "Treecko"]
        ),
        StoryChapterGuide(
            id: 18, act: "Main Story", chapter: "Chapter 18", title: "Lapras",
            dungeon: "Hidden Land (15F) → Hidden Highland (8F)", bossName: "Dusknoir & Six Sableye", bossDexID: 477,
            summary: "Ride Lapras across the Sea of Time and defeat Dusknoir in a final showdown.",
            walkthroughBody: "Lapras carries your team across the dimensional sea to the Hidden Land. At the Old Ruins, Dusknoir ambushes you with six Sableye, and Grovyle sacrifices himself to drag Dusknoir back to the future.",
            bossTactics: "Use a Foe-Hold Orb or Blizzard/Discharge on Turn 1 to freeze all six Sableye, then focus Dusknoir.",
            relatedArticles: ["Foe-Hold & Cleanse Orbs", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 19, act: "Main Story", chapter: "Chapter 19", title: "To Temporal Tower",
            dungeon: "Temporal Tower (13F) → Temporal Spire (10F)", bossName: "None (Final Ascent)", bossDexID: 474,
            summary: "Ascend all 23 floors of the collapsing Temporal Tower with the five Time Gears.",
            walkthroughBody: "The Rainbow Stoneship flies you to Temporal Tower. Climb 13 floors of Temporal Tower and 10 floors of Temporal Spire while avoiding Porygon-Z's Discharge and Salamence.",
            bossTactics: "Keep a Pure Seed or Luminous Orb for Temporal Spire's Monster Houses—Porygon-Z's Discharge can burn through Reviver Seeds rapidly.",
            relatedArticles: ["Pure Seed", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 20, act: "Main Story", chapter: "Chapter 20", title: "The Last Adventure",
            dungeon: "Temporal Pinnacle", bossName: "Primal Dialga", bossDexID: 483,
            summary: "Defeat Primal Dialga, restore the Time Gears, and unlock the Post-Game & Special Episode 5!",
            walkthroughBody: "At Temporal Pinnacle, Primal Dialga attacks in a frenzy. Defeating him places the five Time Gears back into the tower, restoring time—though your hero fades away until Dialga revives you months later on the beach!",
            bossTactics: "Turn 1: Throw a Vile Seed + Sleep/X-Eye Seed. Turn 2: Eat a Violent Seed. Turn 3+: Unload linked moves before Roar of Time hits. Unlocks Special Episode 5: In the Future of Darkness and Post-Game Chapters 21–28!",
            relatedArticles: ["Primal Dialga", "Special Episode 5: In the Future of Darkness", "Vile Seed", "Violent Seed"]
        ),

        // POST-GAME STORY (CHAPTERS 21-28)
        StoryChapterGuide(
            id: 21, act: "Post-Game Story", chapter: "Chapter 21", title: "The Guild Graduation",
            dungeon: "Mystifying Forest (13F + Clearing)", bossName: "Guildmaster Wigglytuff & Guild", bossDexID: 40,
            summary: "Pass Wigglytuff's graduation exam to graduate from the Guild and unlock Secret Rank!",
            walkthroughBody: "Several months after saving the world, Chatot announces your graduation exam: retrieve a treasure from Mystifying Forest. At the clearing, the 'Grand Master of All Things Bad' turns out to be Wigglytuff and the entire Guild!",
            bossTactics: "You face 8 enemies at once (Wigglytuff, Chatot, Sunflora, Loudred, Bidoof, Chimecho, Diglett, Dugtrio). Pop a Foe-Hold Orb or Totter Orb immediately and spam room-wide moves like Blizzard or Discharge. Reward: Team Name Change, Sharpedo Bluff home, and recruit evolution at Luminous Spring!",
            relatedArticles: ["Guildmaster Wigglytuff & Guild", "Foe-Hold & Cleanse Orbs"]
        ),
        StoryChapterGuide(
            id: 22, act: "Post-Game Story", chapter: "Chapter 22", title: "Scizor's Rescue",
            dungeon: "Blizzard Island (20F) → Crevice Cave (10F + Lower 4F)", bossName: "Froslass", bossDexID: 478,
            summary: "Rescue the legendary explorer Scizor from Froslass to earn the Secret Rank!",
            walkthroughBody: "Mr. Mime in Treasure Town tells you Scizor went missing on Blizzard Island. Battle through Hail weather in Blizzard Island and Crevice Cave to free Scizor from Froslass.",
            bossTactics: "Froslass is Ice/Ghost (weak to Fire, Rock, Ghost, Dark, Steel) and uses Hail + Ominous Wind. Bring Fire/Rock moves and Oran Berries. Reward: Secret Rank (unlocks Zero Isle & Seven Treasures)!",
            relatedArticles: ["Reviver Seed", "Oran Berry"]
        ),
        StoryChapterGuide(
            id: 23, act: "Post-Game Story", chapter: "Chapter 23", title: "Surrounded Sea & Manaphy",
            dungeon: "Surrounded Sea (19F) → Miracle Sea (18F + Deep 4F)", bossName: "Gyarados", bossDexID: 130,
            summary: "Hatch a Manaphy Egg, cure its fever with Phione Dew, and recruit Manaphy!",
            walkthroughBody: "After exploring Surrounded Sea, you find an Egg that hatches into Manaphy. When Manaphy falls ill from living on land, defeat Gyarados in Miracle Sea to obtain Phione Dew. Later, Manaphy returns to join your team and unlocks Marine Resort!",
            bossTactics: "Gyarados is 1.96× weak to Electric! Feed Manaphy two Blue Gummis when it gets hungry on the beach. Marine Resort is the best Gummi-farming dungeon in the game.",
            relatedArticles: ["Blue Gummi", "Wonder Gummi"]
        ),
        StoryChapterGuide(
            id: 24, act: "Post-Game Story", chapter: "Chapter 24", title: "Aegis Cave & Team Charm",
            dungeon: "Aegis Cave (Ice / Rock / Steel Chambers + Pit)", bossName: "Regigigas, Hitmonlee & Bronzong", bossDexID: 486,
            summary: "Team up with Team Charm (Lopunny, Gardevoir, Medicham) to solve the Unown seals and defeat Regigigas.",
            walkthroughBody: "Team Charm visits the Guild with a key to Aegis Cave. To open each chamber door, defeat Unown on that floor to collect Unown Stones spelling I-C-E, R-O-C-K, and S-T-E-E-L, then defeat Regice, Regirock, and Registeel before facing Regigigas.",
            bossTactics: "In Aegis Cave Pit, Regigigas is backed by 4 Hitmonlee and 4 Bronzong. Use a Foe-Hold Orb or Blizzard/Heat Wave to clear the guards first.",
            relatedArticles: ["Regigigas & Guardians", "Special Episode 4: Here Comes Team Charm!"]
        ),
        StoryChapterGuide(
            id: 25, act: "Post-Game Story", chapter: "Chapter 25", title: "Mt. Travail & The Nightmare",
            dungeon: "Mt. Travail (19F) → The Nightmare (17F)", bossName: "Drowzee & Cresselia (Story)", bossDexID: 488,
            summary: "Climb Mt. Travail to enlist Drowzee's help entering Azurill's endless nightmare.",
            walkthroughBody: "Azurill is trapped in an unbreakable nightmare. Climb Mt. Travail to recruit Drowzee's psychic powers, then enter The Nightmare dream world where Cresselia warns you that your existence is distorting space.",
            bossTactics: "Stock up on Max Elixirs and Reviver Seeds—the next two chapters are the toughest in the post-game.",
            relatedArticles: ["Friend Bow", "Reviver Seed"]
        ),
        StoryChapterGuide(
            id: 26, act: "Post-Game Story", chapter: "Chapter 26", title: "Spacial Rift",
            dungeon: "Spacial Rift (15F) → Deep Spacial Rift (9F + Bottom)", bossName: "Palkia", bossDexID: 484,
            summary: "Get abducted by Palkia, survive Spacial Rift, and uncover Darkrai's master plan!",
            walkthroughBody: "Palkia drags you and your partner into Spacial Rift to eliminate the dimensional distortion. After defeating Palkia, the real Cresselia arrives and exposes Darkrai as the true mastermind behind Temporal Tower's collapse and the spatial distortion.",
            bossTactics: "Palkia is Water/Dragon (only weak to Dragon in Gen 4) and spams Spacial Rend. Throw a Sleep Seed or X-Eye Seed immediately and use Vile + Violent Seeds.",
            relatedArticles: ["Palkia", "Vile Seed", "Violent Seed"]
        ),
        StoryChapterGuide(
            id: 27, act: "Post-Game Story", chapter: "Chapter 27", title: "Dark Crater (True Final Boss)",
            dungeon: "Dark Crater (15F) → Deep Dark Crater (14F + Pit)", bossName: "Darkrai & Rhyperior Crew", bossDexID: 491,
            summary: "Descend 29 floors into Dark Crater with Cresselia to defeat Darkrai once and for all!",
            walkthroughBody: "Cresselia joins your party as a mandatory guest as you descend 29 brutal floors of Dark Crater to confront Darkrai and his squad (Rhyperior, Magmortar, Mismagius, Aggron, Magnezone, Arbok).",
            bossTactics: "CRITICAL TIP: Rhyperior has LightningRod, which absorbs ALL Electric moves (including Discharge)! Give Cresselia a Defensive Scarf/Joy Ribbon, throw a Blinker/X-Eye Seed at Darkrai, and use Blizzard/Heat Wave/Earth Power instead of Electric attacks.",
            relatedArticles: ["Darkrai & Minions", "Reviver Seed", "Sleep Seed & X-Eye Seed"]
        ),
        StoryChapterGuide(
            id: 28, act: "Post-Game Story", chapter: "Chapter 28", title: "Hero Evolution, Sky Peak & Seven Treasures",
            dungeon: "Luminous Spring, Sky Peak & 7 Treasure Dungeons", bossName: "Shaymin & 7 Guardians", bossDexID: 492,
            summary: "Unlock Hero & Partner evolution, climb Sky Peak with Shaymin, and conquer the Seven Treasures!",
            walkthroughBody: "With Darkrai defeated and Palkia appeased, Luminous Spring finally allows your Hero and Partner to evolve! You also unlock Shaymin Village & Sky Peak (earning the Gracidea Flower for Sky Forme) plus the 7 Challenge Letter dungeons (Bottomless Sea, Shimmer Desert, Mt. Avalanche, Giant Volcano, World Abyss, Sky Stairway, Mystery Jungle).",
            bossTactics: "Equip matching 7-Treasure instruments (+15% recruit rate) or a Golden Mask (+24%) to recruit Mew, Celebi, Lugia, Ho-Oh, Latias, Latios, and Darkrai.",
            relatedArticles: ["Gracidea", "Golden Mask / Amber Tear", "Secret Slab & Mystery Part"]
        )
    ]
}

struct FullPersonalityQuizView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var gender: String = "Male"
    @State private var scores: [String: Int] = [:]
    @State private var currentQ: Int = 0
    @State private var quizFinished: Bool = false

    private var winningNature: String {
        scores.max(by: { $0.value < $1.value })?.key ?? "Brave"
    }

    private var heroMatch: (Int, String) {
        switch (gender, winningNature) {
        case ("Male", "Brave"), ("Female", "Hasty"): return (25, "Pikachu")
        case ("Male", "Sassy"), ("Female", "Bold"): return (447, "Riolu")
        case ("Male", "Hasty"), ("Female", "Quiet"): return (403, "Shinx")
        case ("Female", "Relaxed"): return (37, "Vulpix")
        case ("Female", "Jolly"): return (133, "Eevee")
        case ("Male", "Relaxed"): return (231, "Phanpy")
        case ("Female", "Naive"): return (300, "Skitty")
        case ("Male", "Lonely"), ("Female", "Docile"): return (1, "Bulbasaur")
        case ("Male", "Docile"), ("Female", "Brave"): return (4, "Charmander")
        case ("Male", "Quirky"), ("Female", "Bold"): return (7, "Squirtle")
        case ("Male", "Calm"), ("Female", "Quiet"): return (152, "Chikorita")
        case ("Male", "Timid"), ("Female", "Calm"): return (155, "Cyndaquil")
        case ("Male", "Jolly"), ("Female", "Sassy"): return (158, "Totodile")
        case ("Male", "Quiet"), ("Female", "Hardy"): return (252, "Treecko")
        case ("Male", "Hardy"), ("Female", "Rash"): return (255, "Torchic")
        case ("Male", "Rash"), ("Female", "Lonely"): return (258, "Mudkip")
        case ("Male", "Bold"), ("Female", "Timid"): return (387, "Turtwig")
        case ("Male", "Naive"), ("Female", "Impish"): return (390, "Chimchar")
        case ("Male", "Impish"), ("Female", "Quirky"): return (393, "Piplup")
        default: return (25, "Pikachu")
        }
    }

    var body: some View {
        let t = themeMgr.current
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Explorers of Sky Personality Test")
                    .font(.headline)
                    .foregroundColor(t.gold)
                Spacer()
                if quizFinished || currentQ > 0 {
                    Button("Restart") {
                        scores = [:]
                        currentQ = 0
                        quizFinished = false
                    }
                    .font(.caption.bold())
                    .foregroundColor(t.accent)
                }
            }

            Picker("Character Gender", selection: $gender) {
                Text("Male").tag("Male")
                Text("Female").tag("Female")
            }
            .pickerStyle(.segmented)

            if !quizFinished {
                let q = PMDExtraData.quizQuestions[currentQ]
                Text("Question \(currentQ + 1) of \(PMDExtraData.quizQuestions.count)")
                    .font(.caption2.bold())
                    .foregroundColor(t.accent)
                Text(q.prompt)
                    .font(.subheadline.bold())

                ForEach(0..<q.options.count, id: \.self) { idx in
                    let opt = q.options[idx]
                    Button {
                        for (nat, pts) in opt.naturePoints {
                            scores[nat, default: 0] += pts
                        }
                        if currentQ + 1 < PMDExtraData.quizQuestions.count {
                            currentQ += 1
                        } else {
                            quizFinished = true
                        }
                    } label: {
                        Text(opt.text)
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(t.background)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                HStack(spacing: 14) {
                    CachedPokemonPortrait(dexID: heroMatch.0, fallbackSymbol: "sparkles", size: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your Aura Nature: \(winningNature)")
                            .font(.caption.bold())
                            .foregroundColor(t.gold)
                        Text("You are \(heroMatch.1)!")
                            .font(.title3.bold())
                            .foregroundColor(t.accent)
                        Text("Best Partner Synergy: Pick a Water or Grass type if Fire/Electric, or Electric/Fire if Water/Grass.")
                            .font(.caption2)
                            .foregroundColor(t.secondaryText)
                    }
                }
                .padding(10)
                .background(t.background)
                .cornerRadius(10)
            }
        }
        .pmdCard()
    }
}
