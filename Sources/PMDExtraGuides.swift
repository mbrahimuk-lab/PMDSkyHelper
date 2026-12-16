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

struct CafeMilestone: Identifiable {
    let id: String
    let title: String
    let trigger: String
    let reward: String
}

struct StoryChapterGuide: Identifiable {
    let id: Int
    let chapter: String
    let title: String
    let dungeon: String
    let summary: String
    let tip: String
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
        EvolutionRule(id: 447, baseName: "Riolu", evolvedName: "Lucario", requirement: "2★ IQ (200+ IQ) + Sun Ribbon at Luminous Spring"),
        EvolutionRule(id: 133, baseName: "Eevee", evolvedName: "Espeon / Umbreon / Leafeon / Glaceon", requirement: "2★ IQ + Sun Ribbon (Espeon) / Lunar Ribbon (Umbreon) / Moss Rock (Leafeon) / Frozen Rock (Glaceon)"),
        EvolutionRule(id: 25, baseName: "Pikachu", evolvedName: "Raichu", requirement: "Thunderstone at Luminous Spring (Post-Graduation / Darkrai)"),
        EvolutionRule(id: 37, baseName: "Vulpix", evolvedName: "Ninetales", requirement: "Fire Stone at Luminous Spring"),
        EvolutionRule(id: 403, baseName: "Shinx", evolvedName: "Luxio → Luxray", requirement: "Lv. 15 → Lv. 30 at Luminous Spring"),
        EvolutionRule(id: 231, baseName: "Phanpy", evolvedName: "Donphan", requirement: "Lv. 25 at Luminous Spring"),
        EvolutionRule(id: 300, baseName: "Skitty", evolvedName: "Delcatty", requirement: "Moon Stone at Luminous Spring"),
        EvolutionRule(id: 406, baseName: "Budew", evolvedName: "Roselia → Roserade", requirement: "2★ IQ + Sun Ribbon → Shiny Stone"),
        EvolutionRule(id: 446, baseName: "Munchlax", evolvedName: "Snorlax", requirement: "2★ IQ (200+ IQ) at Luminous Spring"),
        EvolutionRule(id: 172, baseName: "Pichu", evolvedName: "Pikachu", requirement: "2★ IQ (200+ IQ) at Luminous Spring"),
        EvolutionRule(id: 64, baseName: "Kadabra / Haunter / Machoke / Graveler", evolvedName: "Alakazam / Gengar / Machamp / Golem", requirement: "Link Cable at Luminous Spring"),
        EvolutionRule(id: 123, baseName: "Scyther / Onix / Steelix", evolvedName: "Scizor / Steelix", requirement: "Link Cable + Metal Coat at Luminous Spring"),
        EvolutionRule(id: 281, baseName: "Kirlia (Male) / Snorunt (Female)", evolvedName: "Gallade / Froslass", requirement: "Dawn Stone at Luminous Spring")
    ]

    static let cafeMilestones: [CafeMilestone] = [
        CafeMilestone(id: "c1", title: "Big Win Jackpot Drink", trigger: "Blend any Gummi or Berry at Spinda's Café", reward: "Grants +3 to +5 IQ plus permanent HP, Atk, Sp. Atk, Def, or Sp. Def boosts—and occasionally unlocks a new dungeon!"),
        CafeMilestone(id: "c2", title: "Recycle Shop Prize Tickets", trigger: "Trade 2–4 unneeded items at Wynaut & Wobbuffet's counter", reward: "Win Bronze, Silver, Gold, or Prism Tickets for Reviver Seeds, Joy Seeds, Gummis, and TMs."),
        CafeMilestone(id: "c3", title: "100+ Recycles Milestone", trigger: "Recycle 100 total items at Spinda's Café", reward: "Unlocks new dungeons on the map and rare exclusive stock in the Recycle Shop."),
        CafeMilestone(id: "c4", title: "Cradily's Swap Shop (1★ / 2★ → 3★)", trigger: "Bring two 1★ or 2★ species-specific Exclusive Items", reward: "Swaps them into higher-tier 2★ or 3★ Exclusive Items (like Space Globe or Golden Mask equivalents).")
    ]

    static let storyWalkthrough: [StoryChapterGuide] = [
        StoryChapterGuide(id: 1, chapter: "Chapter 1", title: "A Storm at Sea", dungeon: "Beach Cave (B1F–B4F + Pit)", summary: "Meet your partner on the beach, recover the stolen Relic Fragment from Koffing & Zubat, and form your exploration team.", tip: "Equip your starter bow and keep Oran Berries handy for Koffing's Poison Gas."),
        StoryChapterGuide(id: 2, chapter: "Chapter 2", title: "The New Guild Recruits", dungeon: "Drenched Bluff (B1F–B6F)", summary: "Join Wigglytuff's Guild, meet Chatot, Bidoof, Sunflora, Loudred, and Croagunk, and rescue Spoink's missing pearl.", tip: "Learn how sentry duty works—matching footprints earns easy early Reviver Seeds & Gummis."),
        StoryChapterGuide(id: 3, chapter: "Chapter 3", title: "The Scream", dungeon: "Mt. Bristle (1F–9F + Peak)", summary: "Take on your first outlaw bounty to catch Drowzee and rescue Azurill at the summit.", tip: "Drowzee uses Confusion & Disable—bring a Pecha/Cheri Berry or Sleep Seed."),
        StoryChapterGuide(id: 4, chapter: "Chapter 4", title: "The Gatekeepers", dungeon: "Waterfall Cave (B1F–B8F)", summary: "Discover the hidden room behind the waterfall and uncover the vision of the Time Gears.", tip: "Unlocks Special Episode 1 (Bidoof's Wish) on the main menu!"),
        StoryChapterGuide(id: 5, chapter: "Chapter 5", title: "The First Official Exploration", dungeon: "Apple Woods (1F–12F)", summary: "Search for Perfect Apples for Guildmaster Wigglytuff before Team Skull sabotages your mission.", tip: "Farm extra Apples and Bug/Grass Gummis here before triggering the cutscene on 12F."),
        StoryChapterGuide(id: 6, chapter: "Chapter 6", title: "Team Skull", dungeon: "Craggy Coast → Mt. Horn (14F)", summary: "Travel through Craggy Coast, Side Path, and Mt. Horn to reach the Guild's Base Camp.", tip: "Use Kangaskhan Rocks at mid-dungeon checkpoints to store items and save."),
        StoryChapterGuide(id: 7, chapter: "Chapter 7", title: "The Guild's Big Expedition", dungeon: "Foggy Forest (11F) → Steam Cave (15F)", summary: "Explore Fogbound Lake and confront the Groudon illusion guarding the Time Gear.", tip: "Water/Grass moves shred Groudon. Completing this unlocks Special Episode 2 (Igglybuff the Prodigy)."),
        StoryChapterGuide(id: 8, chapter: "Chapter 8", title: "Groudon's Heart", dungeon: "Upper Steam Cave (7F + Peak)", summary: "Witness Uxie protect the Fogbound Lake Time Gear and return to Treasure Town as heroes.", tip: "Stock up on Max Elixirs and Reviver Seeds at Kecleon's shop afterward."),
        StoryChapterGuide(id: 9, chapter: "Chapter 9", title: "The Mystery of Fogbound Lake", dungeon: "Amp Plains (10F) → Far Amp Plains (9F)", summary: "Track the thief stealing Time Gears and battle Luxray and the Luxio tribe.", tip: "Luxray & Luxio spam Discharge and Charge—bring Ground moves or Reviver Seeds!"),
        StoryChapterGuide(id: 10, chapter: "Chapter 10", title: "Dusknoir", dungeon: "Northern Desert (15F) → Quicksand Cave (20F)", summary: "Meet the famous explorer Dusknoir and face Mesprit in the subterranean lake.", tip: "Quicksand Cave has Sandstorm weather—bring Oran Berries since natural HP regen stops."),
        StoryChapterGuide(id: 11, chapter: "Chapter 11", title: "Grovyle the Thief", dungeon: "Crystal Cave (11F) → Crystal Crossing (13F)", summary: "Solve the crystal color puzzle (turn all crystals Blue) to confront Grovyle at Crystal Lake.", tip: "Unlocks Special Episode 3 (Today's \"Oh My Gosh\") after clearing Northern Desert/Crystal arc."),
        StoryChapterGuide(id: 12, chapter: "Chapter 12", title: "The Only Option", dungeon: "Treasure Town Story Arc", summary: "Grovyle captures Azelf's Time Gear while Dusknoir reveals Grovyle is a criminal from the future.", tip: "Spend time preparing your Treasure Bag and linking your best boss-killing moves."),
        StoryChapterGuide(id: 13, chapter: "Chapter 13", title: "Dusknoir's Secret", dungeon: "Chasm Cave (8F) → Dark Hill (15F)", summary: "Dusknoir ambushes you and drags your team through a dimensional hole into the paralyzed future!", tip: "Ghost and Dark types fill Dark Hill—bring high-PP moves and Max Elixirs."),
        StoryChapterGuide(id: 14, chapter: "Chapter 14", title: "Into the Future", dungeon: "Sealed Ruin (8F) → Deep Sealed Ruin (6F)", summary: "Escape Sableye's execution, ally with Grovyle, and defeat Spiritomb to reach the Passage of Time.", tip: "Spiritomb uses Ominous Wind (which can boost all its stats)—throw a Sleep or X-Eye Seed turn 1."),
        StoryChapterGuide(id: 15, chapter: "Chapter 15", title: "The Secret of the Planet's Paralysis", dungeon: "Dusk Forest (8F) → Deep Dusk Forest (12F) → Treeshroud Forest (20F)", summary: "Learn how Temporal Tower's collapse froze time and race Celebi to the Passage of Time.", tip: "Unlocks Special Episode 4 (Here Comes Team Charm!) once you return to the present."),
        StoryChapterGuide(id: 16, chapter: "Chapter 16", title: "A New Dawn", dungeon: "Return to Treasure Town", summary: "Escape Dusknoir and Primal Dialga's ambush with Shiny Celebi's help and return to the present.", tip: "Check Spinda's Café and the Dojo to train up before the final stretch."),
        StoryChapterGuide(id: 17, chapter: "Chapter 17", title: "The Guild's Crew", dungeon: "Brine Cave (9F) → Lower Brine Cave (5F)", summary: "Team up with Chatot to reach the Hidden Land ferry, defeating Kabutops and two Omastar.", tip: "Grass and Electric moves hit Kabutops/Omastar for 1.4×–1.96× damage."),
        StoryChapterGuide(id: 18, chapter: "Chapter 18", title: "Lapras", dungeon: "Hidden Land (15F) → Hidden Highland (8F)", summary: "Ride Lapras across the Sea of Time to the ancient ruins and battle Dusknoir & his Sableye squad.", tip: "Use a Foe-Hold Orb or Blizzard/Discharge immediately to neutralize the Sableye adds."),
        StoryChapterGuide(id: 19, chapter: "Chapter 19", title: "To Temporal Tower", dungeon: "Temporal Tower (13F) → Temporal Spire (10F)", summary: "Climb the crumbling tower with all 5 Time Gears before time stops forever.", tip: "Beware Porygon-Z's Discharge in Monster Houses! Keep Reviver Seeds, Vile Seeds, and Violent Seeds ready."),
        StoryChapterGuide(id: 20, chapter: "Chapter 20", title: "The Last Adventure", dungeon: "Temporal Pinnacle (Final Boss)", summary: "Defeat Primal Dialga at the summit, restore the Time Gears, and unlock the Post-Game + Special Episode 5!", tip: "Throw a Vile Seed + Sleep/X-Eye Seed at Primal Dialga on Turn 1, eat a Violent Seed, and unload linked moves.")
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
