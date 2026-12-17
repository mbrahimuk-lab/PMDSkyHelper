import SwiftUI

// MARK: - Extended Offline Encyclopedia Models

struct WikiIQSkillEntry: Identifiable, Hashable {
    let id: String
    let name: String
    let iqRequired: String
    let groups: [String]
    let role: String
    let effect: String
}

struct WikiTrapEntry: Identifiable, Hashable {
    let id: String
    let name: String
    let danger: String
    let effect: String
    let counter: String
}

struct WikiConditionEntry: Identifiable, Hashable {
    let id: String
    let name: String
    let kind: String // "Weather" or "Status"
    let icon: String
    let effect: String
    let tip: String
}

struct WikiExplorerRankEntry: Identifiable, Hashable {
    let id: Int
    let name: String
    let points: String
    let bagSize: Int
    let bonus: String
}

struct WikiLegendaryGuideEntry: Identifiable, Hashable {
    let id: Int
    let name: String
    let dexID: Int
    let location: String
    let requirement: String
    let recruitNote: String
}

// MARK: - Deep Offline Explorers of Sky Encyclopedia Data

enum PMDWikiEncyclopedia {
    static let extraDungeons: [WikiDungeonEntry] = [
        WikiDungeonEntry(id: "dx1", name: "Drenched Bluff", arc: "Main Story (Ch. 2)", floors: "B1F–B6F", rules: "Standard", boss: "None (Spoink's Pearl)", keyLoot: "Oran Berries, Gravelerocks, Apples", tips: "Your first official Guild job. Anorith and Shellos hit hard if you're under Lv. 7—use partner moves together.", overview: "A misty seaside cliffside where Spoink drops its precious pearl down the chasm.", relatedLinks: ["Oran Berry", "Apple", "Beach Cave"]),
        WikiDungeonEntry(id: "dx2", name: "Waterfall Cave", arc: "Main Story (Ch. 4)", floors: "B1F–B8F + Hot Spring", rules: "Standard", boss: "None", keyLoot: "Blue Gummis, Sleep Seeds, Geo Pebbles", tips: "Watch for Grimer's Poison Gas and Wooper/Barboach's Mud-Slap. Unlocks Special Episode 1 (Bidoof's Wish) on clear!", overview: "A roaring cavern behind the guild's waterfall that leads to the hidden Hot Spring.", relatedLinks: ["Pecha Berry", "Special Episode 1: Bidoof's Wish"]),
        WikiDungeonEntry(id: "dx3", name: "Apple Woods", arc: "Main Story (Ch. 5)", floors: "1F–12F + Clearing", rules: "Standard", boss: "Team Skull (Skuntank, Koffing, Zubat)", keyLoot: "Perfect Apples, Apples, Grass/Green Gummis", tips: "Collect Perfect Apples for Guildmaster Wigglytuff—don't accidentally eat them if you bring them back!", overview: "A sunlit orchard teeming with Bug- and Grass-types where Team Skull ambushes your team.", relatedLinks: ["Apple", "Big Apple", "Team Skull"]),
        WikiDungeonEntry(id: "dx4", name: "Craggy Coast", arc: "Main Story (Ch. 6)", floors: "B1F–B9F", rules: "Standard", boss: "None", keyLoot: "Blue/Gray Gummis, Oran Berries, Escape Orbs", tips: "First leg of the Guild Expedition. Spheal and Wingull attack from water tiles.", overview: "A rugged shoreline trail marking the start of Wigglytuff's Guild expedition toward Fogbound Lake.", relatedLinks: ["Oran Berry", "Blue Gummi"]),
        WikiDungeonEntry(id: "dx5", name: "Mt. Horn", arc: "Main Story (Ch. 6)", floors: "1F–14F", rules: "Bidoof Guest Ally", boss: "None", keyLoot: "Geo Pebbles, Reviver Seeds, Max Elixirs", tips: "Keep Bidoof healthy—if a guest faints, you get kicked out unless you have a Reviver Seed.", overview: "A steep alpine ridge separating Craggy Coast from Foggy Forest.", relatedLinks: ["Bidoof", "Reviver Seed", "Max Elixir"]),
        WikiDungeonEntry(id: "dx6", name: "Foggy Forest", arc: "Main Story (Ch. 7)", floors: "1F–11F", rules: "Permanent Fog Weather", boss: "None", keyLoot: "Grass/Sky Gummis, Heal Seeds, Apples", tips: "Fog weakens Electric moves by 50%! Watch out for Dunsparce's Yawn and Skiploom's Sleep Powder.", overview: "An eerie mist-shrouded woodland surrounding Steam Cave and Fogbound Lake.", relatedLinks: ["Steam Cave", "Chesto Berry"]),
        WikiDungeonEntry(id: "dx7", name: "Northern Desert", arc: "Main Story (Ch. 11)", floors: "1F–15F", rules: "Frequent Sandstorms", boss: "None", keyLoot: "Brown Gummis, Max Elixirs, Warp Seeds", tips: "Sandstorm chips non-Rock/Ground/Steel HP every few turns—carry extra Oran Berries or a Weather-changing move.", overview: "A scorching expanse of dunes hiding the sunken entrance to Quicksand Cave.", relatedLinks: ["Quicksand Cave", "Oran Berry"]),
        WikiDungeonEntry(id: "dx8", name: "Quicksand Cave", arc: "Main Story (Ch. 11)", floors: "B1F–B10F + Pit B10F + Underground Lake", rules: "Midpoint Kangaskhan Rock", boss: "Mesprit", keyLoot: "Brown/Gold Gummis, Sleep Seeds, Reviver Seeds", tips: "Ninjask and Sandslash move fast; throw a Sleep/X-Eye Seed at Mesprit to shut down Confusion and Extrasensory.", overview: "A swirling subterranean sinkhole protecting the Time Gear of Underground Lake.", relatedLinks: ["Mesprit", "Northern Desert", "Sleep Seed & X-Eye Seed"]),
        WikiDungeonEntry(id: "dx9", name: "Chasm Cave", arc: "Main Story (Ch. 14)", floors: "B1F–B8F", rules: "Future World (With Grovyle)", boss: "None", keyLoot: "Max Elixirs, Oran Berries, Escape Orbs", tips: "Grovyle joins your team here! Watch for Drifblim's Ominous Wind and Onix's Screech.", overview: "A bleak cavern in the paralyzed future after escaping Dusknoir's Sableye.", relatedLinks: ["Grovyle", "Dark Hill", "Sealed Ruin"]),
        WikiDungeonEntry(id: "dx10", name: "Dark Hill", arc: "Main Story (Ch. 14)", floors: "1F–15F", rules: "Future World (With Grovyle)", boss: "None", keyLoot: "Purple/Black Gummis, Reviver Seeds", tips: "Ghost-types like Haunter and Duskull pass through walls and hit with Night Shade—keep Grovyle healthy.", overview: "A shadow-choked mountain ridge overlooking the frozen future landscape.", relatedLinks: ["Grovyle", "Sealed Ruin", "Reviver Seed"]),
        WikiDungeonEntry(id: "dx11", name: "Sealed Ruin", arc: "Main Story (Ch. 14)", floors: "B1F–B8F + Deep B6F + Pit", rules: "Midpoint Kangaskhan Rock", boss: "Spiritomb", keyLoot: "Reviver Seeds, Sleep Seeds, Max Elixirs", tips: "Spiritomb has no type weaknesses in Gen 4! Use Vile Seed + Violent Seed + Sleep Seed to melt it safely.", overview: "An ancient dimensional vault where Dusknoir trapped Shiny Celebi's Passage of Time.", relatedLinks: ["Spiritomb", "Vile Seed", "Violent Seed"]),
        WikiDungeonEntry(id: "dx12", name: "Dusk Forest", arc: "Main Story (Ch. 15)", floors: "1F–8F + Deep 12F", rules: "Grovyle & Shiny Celebi Guests", boss: "None (Dusknoir Ambush Story)", keyLoot: "Oran Berries, Apples, Gummis", tips: "Shiny Celebi can heal and support; sprint toward the Passage of Time while avoiding unnecessary wall-ghost fights.", overview: "The paralyzed forest in the future hiding the Passage of Time back to the present.", relatedLinks: ["Celebi", "Grovyle", "Treeshroud Forest"]),
        WikiDungeonEntry(id: "dx13", name: "Treeshroud Forest", arc: "Main Story (Ch. 15)", floors: "1F–20F", rules: "Long 20F Push", boss: "None", keyLoot: "Big Apples, Max Elixirs, Gummis", tips: "One of the longest pre-finale dungeons—bring 2+ Big Apples and 3+ Max Elixirs. Unlocks Special Episode 4 on clear!", overview: "A decaying forest where time is already freezing around the fifth Time Gear.", relatedLinks: ["Big Apple", "Max Elixir", "Special Episode 4: Here Comes Team Charm!"]),
        WikiDungeonEntry(id: "dx14", name: "Hidden Land", arc: "Main Story (Ch. 18)", floors: "1F–15F + Highland 8F + Ruins", rules: "Grovyle Guest + Midpoint Rock", boss: "Dusknoir & Sableye", keyLoot: "Reviver Seeds, Pure Seeds, All-Room Orbs", tips: "Abomasnow summons Hail and Rampardos hits like a truck. Save a Foe-Hold or Totter Orb for Dusknoir's 6 Sableye!", overview: "A legendary continent beyond the sea of time leading to the Rainbow Stoneship.", relatedLinks: ["Dusknoir & Sableye", "Temporal Tower", "Foe-Hold & Cleanse Orbs"]),
        WikiDungeonEntry(id: "dx15", name: "Blizzard Island", arc: "Post-Game (Ch. 22)", floors: "1F–20F", rules: "Hail Weather + Water Terrain", boss: "None (Leads to Crevice Cave)", keyLoot: "Clear/Blue Gummis, Heal Seeds, Reviver Seeds", tips: "First post-game arc rescuing Scizor. Watch for Frostlass/Abomasnow and pack extra food for the back-to-back Crevice Cave.", overview: "A frozen southern island rumored to hide the missing legendary explorer Scizor.", relatedLinks: ["Crevice Cave", "Froslass"]),
        WikiDungeonEntry(id: "dx16", name: "Crevice Cave", arc: "Post-Game (Ch. 22)", floors: "B1F–B10F + Lower B4F + Pit", rules: "Darkrai spawns with Secret Slab", boss: "Froslass", keyLoot: "Clear Gummis, Secret Rank Unlock", tips: "Froslass abuses Snow Cloak and Ominous Wind—use Sure-Shot/Lock-On moves or throw a Sleep Seed first.", overview: "A glacial fissure where Froslass froze the legendary explorer Scizor in ice.", relatedLinks: ["Froslass", "Blizzard Island", "Secret Slab & Mystery Part"]),
        WikiDungeonEntry(id: "dx17", name: "Surrounded Sea", arc: "Post-Game (Ch. 23)", floors: "B1F–B19F + Chamber", rules: "Lugia spawns B18F with Slab", boss: "None (Manaphy's Egg!)", keyLoot: "Blue Gummis, Wonder Chests, Manaphy Egg", tips: "Water-heavy dungeon with Kingdra and Tentacruel. Bring 2 Blue Gummis back to Treasure Town afterward for Manaphy!", overview: "A deep ocean trench guarding the mysterious Wonder Egg that hatches into Manaphy.", relatedLinks: ["Manaphy", "Blue Gummi", "Miracle Sea"]),
        WikiDungeonEntry(id: "dx18", name: "Miracle Sea", arc: "Post-Game (Ch. 23)", floors: "B1F–B18F + Deep B4F + Seabed", rules: "Phione Dew Quest", boss: "Gyarados", keyLoot: "Blue Gummis, Phione Dew", tips: "Electric and Grass moves dominate every floor and tear through Gyarados (4× Electric weakness).", overview: "A shimmering reef inhabited by Phione whose dew cures Manaphy's Sea Fever.", relatedLinks: ["Manaphy", "Surrounded Sea", "Marine Resort"]),
        WikiDungeonEntry(id: "dx19", name: "Mt. Travail", arc: "Post-Game (Ch. 25)", floors: "1F–19F", rules: "No Boss, High-Level Enemies", boss: "None (Drowzee Story)", keyLoot: "Friend Bow, Vitamins, Joy Seeds", tips: "A huge difficulty spike—enemies are Lv. 45+ with strong room moves. Great spot for Friend Bow hunting.", overview: "A treacherous peak where Drowzee retreats in exile before helping enter Azurill's Nightmare.", relatedLinks: ["Friend Bow", "The Nightmare"]),
        WikiDungeonEntry(id: "dx20", name: "The Nightmare", arc: "Post-Game (Ch. 25)", floors: "B1F–B17F", rules: "Psychic/Ghost/Dark Dream World", boss: "None (Cresselia Encounter)", keyLoot: "Purple/Black Gummis, Max Elixirs", tips: "Watch for Hypno, Mismagius, and Perish Song users. Clears the path to Spacial Rift.", overview: "The twisted dreamscape inside Azurill's endless nightmare engineered by Darkrai.", relatedLinks: ["Spacial Rift", "Dark Crater"]),
        WikiDungeonEntry(id: "dx21", name: "Concealed Ruins", arc: "Post-Game (Ch. 24+)", floors: "B1F–B29F + Chamber", rules: "Raikou spawns B20F with Slab", boss: "None (Treasure Vault)", keyLoot: "Evo Items, Golden/Deluxe Boxes, Vitamins", tips: "One of the richest treasure dungeons in Sky—bring Keys for locked chambers and X-Ray Specs!", overview: "Hidden chambers revealed after clearing Aegis Cave, overflowing with rare loot and evolution items.", relatedLinks: ["Aegis Cave", "Key", "X-Ray Specs"]),
        WikiDungeonEntry(id: "dx22", name: "World Abyss", arc: "Seven Treasures", floors: "B1F–B29F + Pit", rules: "Rock Horn Treasure Dungeon", boss: "Giratina", keyLoot: "Rock Horn (+15% Rock Recruit), Dragon/Ghost Loot", tips: "Unlocked via Seven Treasures Wonder Mail S. Giratina hits hard with Ominous Wind & Earth Power—bring Sleep/Vile Seeds.", overview: "A cavernous chasm holding the Rock Horn, one of the legendary Seven Treasures.", relatedLinks: ["Giratina", "Dark Crater", "Golden Mask / Amber Tear"]),
        WikiDungeonEntry(id: "dx23", name: "Sky Stairway", arc: "Seven Treasures", floors: "1F–49F + Apex", rules: "Sky Melodica Treasure Dungeon", boss: "Rayquaza", keyLoot: "Sky Melodica (+15% Flying Recruit)", tips: "49 floors of high-level Flying/Dragon foes—pack 3+ Big Apples, Cleanse Orb, and Ice moves for Rayquaza (4× weak!).", overview: "A celestial staircase climbing above the clouds to Rayquaza's sanctuary.", relatedLinks: ["Rayquaza", "Big Apple", "Cleanse Orb"]),
        WikiDungeonEntry(id: "dx24", name: "Mystery Jungle", arc: "Seven Treasures", floors: "1F–29F + Deep", rules: "Grass Cornet Treasure Dungeon", boss: "Mew", keyLoot: "Grass Cornet (+15% Grass Recruit), Gummis", tips: "Mew uses Transform and Psychic—shut it down with Sleep/X-Eye Seed and bring Golden Mask/Friend Bow to recruit it!", overview: "A lush hidden rainforest protecting the Grass Cornet and the mythical Pokémon Mew.", relatedLinks: ["Mew", "Secret Slab & Mystery Part", "Golden Mask / Amber Tear"]),
        WikiDungeonEntry(id: "dx25", name: "Bottomless Sea", arc: "Seven Treasures", floors: "B1F–B49F + Depth", rules: "Aqua-Monica Treasure Dungeon", boss: "Kyogre", keyLoot: "Aqua-Monica (+15% Water Recruit)", tips: "Kyogre's Drizzle + Hydro Pump can one-shot—throw a Sleep/X-Eye Seed Turn 1 and unload Electric/Grass moves.", overview: "An abyssal trench beneath the ocean where Kyogre guards the Aqua-Monica.", relatedLinks: ["Kyogre", "Sleep Seed & X-Eye Seed", "Reviver Seed"]),
        WikiDungeonEntry(id: "dx26", name: "Shimmer Desert", arc: "Seven Treasures", floors: "1F–9F + Pit", rules: "Terra Cymbal Treasure Dungeon", boss: "Groudon", keyLoot: "Terra Cymbal (+15% Ground Recruit)", tips: "Short 9-floor sprint straight to the real Groudon! Grass & Ice moves melt Groudon cleanly.", overview: "A glittering desert mirage hiding the true Groudon and the Terra Cymbal.", relatedLinks: ["Groudon", "Sleep Seed & X-Eye Seed"]),
        WikiDungeonEntry(id: "dx27", name: "Mt. Avalanche", arc: "Seven Treasures", floors: "1F–19F + Peak", rules: "Icy Flute Treasure Dungeon", boss: "Articuno", keyLoot: "Icy Flute (+15% Ice Recruit)", tips: "Articuno spams Powder Snow and Mind Reader + Sheer Cold—throw a Sleep/X-Eye Seed immediately and hit with Rock/Fire!", overview: "A blizzard-lashed alpine summit guarded by Articuno and the Icy Flute.", relatedLinks: ["Articuno", "Sleep Seed & X-Eye Seed"]),
        WikiDungeonEntry(id: "dx28", name: "Giant Volcano", arc: "Seven Treasures", floors: "1F–19F + Peak", rules: "Fiery Drum Treasure Dungeon", boss: "Heatran", keyLoot: "Fiery Drum (+15% Fire Recruit)", tips: "Heatran has Flash Fire (absorbs Fire) and is 4× weak to Ground—Earth Power/Dig shreds it.", overview: "A molten caldera where Heatran guards the Fiery Drum.", relatedLinks: ["Heatran", "Reviver Seed"]),
        WikiDungeonEntry(id: "dx29", name: "Star Cave", arc: "Special Episode 1 / Post-Game", floors: "B1F–B14F + Pit", rules: "Unlocked after Bidoof's Wish", boss: "Jirachi", keyLoot: "Star Cave Wishes (Money / Items / Recruits)", tips: "Re-visit Star Cave in the main story to challenge Jirachi and recruit it!", overview: "A crystalline grotto twinkling with starlight where the Wish Pokémon Jirachi sleeps.", relatedLinks: ["Jirachi", "Special Episode 1: Bidoof's Wish"]),
        WikiDungeonEntry(id: "dx30", name: "Zero Isle South & Center", arc: "Ultimate Challenge", floors: "99F (South) / 50F (Center)", rules: "South: Lv.1 Solo No Items/IQ | Center: Max Toughness", boss: "None", keyLoot: "Wonder Chest, Miracle Chest, Exclusive Relics", tips: "Zero Isle South is the iconic Lv.1 roguelike challenge (Drifblim, Smoochum, Spiritomb shine). Center lets you bring Lv.100 teams + items against Lv.90+ foes.", overview: "The hardest dungeons on Zero Isle—testing both raw Lv.1 survival skill and fully maxed endgame teams.", relatedLinks: ["Zero Isle North / East / West", "Destiny Tower", "Pass Scarf"])
    ]

    static let extraBosses: [WikiBossEntry] = [
        WikiBossEntry(id: 109, name: "Koffing & Zubat", location: "Beach Cave Pit (Ch. 1)", hp: "~75 HP each", types: "Poison / Flying", strategy: "Your very first boss fight! Focus down Zubat first so Supersonic doesn't confuse your team, then finish Koffing with your partner.", moveset: "Smog, Tackle, Leech Life, Supersonic", relatedLinks: ["Beach Cave", "Oran Berry"]),
        WikiBossEntry(id: 435, name: "Team Skull", location: "Apple Woods Clearing (Ch. 5)", hp: "Story Ambush", types: "Poison / Dark", strategy: "Skuntank uses a cutscene Noxious Gas combo in Chapter 5—save your Reviver Seeds because this encounter ends by story.", moveset: "Noxious Gas, Smog, Bite", relatedLinks: ["Apple Woods"]),
        WikiBossEntry(id: 481, name: "Mesprit", location: "Underground Lake (Ch. 11)", hp: "~420 HP", types: "Psychic", strategy: "Mesprit opens with Confusion/Extrasensory and can hit from range. Throw a Sleep Seed or X-Eye Seed Turn 1, then burst with Bug/Ghost/Dark moves.", moveset: "Confusion, Extrasensory, Imprison, Swift", relatedLinks: ["Quicksand Cave", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 442, name: "Spiritomb", location: "Sealed Ruin Pit (Ch. 14)", hp: "~460 HP", types: "Ghost / Dark", strategy: "Zero type weaknesses in Gen 4! Grovyle fights with you—throw a Vile Seed + Sleep Seed, then link your highest-power moves.", moveset: "Ominous Wind, Shadow Sneak, Confuse Ray, Feint Attack", relatedLinks: ["Sealed Ruin", "Vile Seed", "Grovyle"]),
        WikiBossEntry(id: 478, name: "Froslass", location: "Crevice Cave Pit (Ch. 22)", hp: "~520 HP", types: "Ice / Ghost", strategy: "Watch out for Hail + Snow Cloak evasion and Ominous Wind omni-boosts. Lock Froslass down with Sleep/X-Eye Seed and Fire/Rock/Ghost/Dark moves.", moveset: "Ominous Wind, Icy Wind, Hail, Confuse Ray, Double Team", relatedLinks: ["Crevice Cave", "Blizzard Island", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 130, name: "Gyarados", location: "Miracle Seabed (Ch. 23)", hp: "~560 HP", types: "Water / Flying", strategy: "4× weak to Electric! Throw a Stun/Sleep Seed before Dragon Rage or Hydro Pump lands, then unload Electric moves.", moveset: "Hydro Pump, Dragon Rage, Bite, Twister, Thrash", relatedLinks: ["Miracle Sea", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 377, name: "Regirock, Regice & Registeel", location: "Aegis Cave Chambers (Ch. 24)", hp: "~480 HP each", types: "Rock / Ice / Steel", strategy: "All three are weak to Fighting! Use a Sleep Seed or Focus Blast/Brick Break while conserving Reviver Seeds for Regigigas at the pit.", moveset: "Superpower, Lock-On, Zap Cannon, Ice Beam, Metal Claw", relatedLinks: ["Aegis Cave", "Regigigas & Guardians"]),
        WikiBossEntry(id: 385, name: "Jirachi", location: "Star Cave Pit (Sp. Ep. 1 / Main)", hp: "~450 HP", types: "Steel / Psychic", strategy: "Watch for Doom Desire and Rest. Keep pressure on with Fire/Ground moves (or Bidoof's Defense Curl + Rollout in Special Episode 1).", moveset: "Confusion, Swift, Rest, Doom Desire, Wish", relatedLinks: ["Star Cave", "Special Episode 1: Bidoof's Wish"]),
        WikiBossEntry(id: 487, name: "Giratina", location: "World Abyss Pit (Seven Treasures)", hp: "~750 HP", types: "Ghost / Dragon", strategy: "Bring Ice, Dragon, Ghost, or Dark moves plus a Sleep/Vile Seed. Ominous Wind can boost all of Giratina's stats if left unchecked.", moveset: "Ominous Wind, Shadow Force, Earth Power, Dragon Claw", relatedLinks: ["World Abyss", "Vile Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 384, name: "Rayquaza", location: "Sky Stairway Apex (Seven Treasures)", hp: "~800 HP", types: "Dragon / Flying", strategy: "4× weak to Ice! Air Lock cancels weather. Throw a Sleep Seed Turn 1, eat a Violent Seed, and launch Ice Beam or Blizzard.", moveset: "Outrage, Hyper Beam, Crunch, Air Slash, AncientPower", relatedLinks: ["Sky Stairway", "Violent Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 382, name: "Kyogre", location: "Bottomless Sea Depth (Seven Treasures)", hp: "~780 HP", types: "Water", strategy: "Drizzle boosts its Water attacks immediately. Sleep/X-Eye Seed Turn 1 is essential so Hydro Pump / Water Spout never fires.", moveset: "Hydro Pump, Water Spout, Ice Beam, AncientPower, Body Slam", relatedLinks: ["Bottomless Sea", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 383, name: "Groudon", location: "Shimmer Desert Pit (Seven Treasures)", hp: "~760 HP", types: "Ground", strategy: "Drought weakens Water moves—use Grass or Ice moves instead! Vile Seed + Sleep Seed makes this a clean clear.", moveset: "Earthquake, SolarBeam, Fire Blast, Hammer Arm, AncientPower", relatedLinks: ["Shimmer Desert", "Vile Seed", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 144, name: "Articuno", location: "Mt. Avalanche Peak (Seven Treasures)", hp: "~700 HP", types: "Ice / Flying", strategy: "4× weak to Rock! Never let Articuno chain Mind Reader into Sheer Cold—shut it down with Sleep/X-Eye Seed immediately.", moveset: "Powder Snow, Ice Beam, Mind Reader, Sheer Cold, Agility", relatedLinks: ["Mt. Avalanche", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 485, name: "Heatran", location: "Giant Volcano Peak (Seven Treasures)", hp: "~720 HP", types: "Fire / Steel", strategy: "4× weak to Ground and immune to Fire (Flash Fire). Earth Power or Dig after a Sleep Seed finishes it fast.", moveset: "Lava Plume, Iron Head, Earth Power, Fire Spin, Scary Face", relatedLinks: ["Giant Volcano", "Sleep Seed & X-Eye Seed"]),
        WikiBossEntry(id: 151, name: "Mew", location: "Mystery Jungle Deep (Seven Treasures)", hp: "~620 HP", types: "Psychic", strategy: "Mew uses Transform and Psychic and has a solid recruit chance with Golden Mask/Friend Bow. Use Sleep Seed + Bug/Dark/Ghost moves.", moveset: "Transform, Psychic, Mega Punch, Metronome, Barrier", relatedLinks: ["Mystery Jungle", "Golden Mask / Amber Tear"])
    ]

    static let allIQGroups: [WikiIQGroupEntry] = PMDWikiDatabase.iqGroups + [
        WikiIQGroupEntry(id: "I", group: "IQ Group I (Mythics & Tricksters)", notableMembers: "Mew, Deoxys, Rotom, Spiritomb, Dusknoir, Froslass, Uxie, Mesprit, Azelf", standoutSkills: "Fast Friend, Map Surveyor, Stair Sensor, Pierce Hurler, Trap Buster, PP Saver"),
        WikiIQGroupEntry(id: "J", group: "IQ Group J (Fortresses & Construct)", notableMembers: "Porygon-Z, Magnezone, Metagross, Bronzong, Regigigas, Probopass, Registeel", standoutSkills: "Brick-Tough, Bodyguard, Concentrator, PP Saver, Map Surveyor, Multitalent")
    ]

    static let iqSkills: [WikiIQSkillEntry] = [
        WikiIQSkillEntry(id: "iq_fast_friend", name: "Fast Friend", iqRequired: "6★ (600 IQ)", groups: ["B", "G", "H", "I"], role: "Recruit", effect: "Adds +1.0% recruitment bonus—crucial alongside Golden Mask & Lv.90+ to make Kecleon (-33.9%) recruitable!"),
        WikiIQSkillEntry(id: "iq_map_surveyor", name: "Map Surveyor", iqRequired: "5★ (450–500 IQ)", groups: ["A", "B", "G", "H", "I", "J"], role: "Exploration", effect: "Reveals the entire floor layout automatically as soon as you enter every floor (permanent Luminous Orb effect)."),
        WikiIQSkillEntry(id: "iq_stair_sensor", name: "Stair Sensor", iqRequired: "4★ (350–400 IQ)", groups: ["A", "D", "G", "I"], role: "Exploration", effect: "Points a directional arrow toward the floor's staircase upon arriving on each floor."),
        WikiIQSkillEntry(id: "iq_all_terrain", name: "All-Terrain Hiker", iqRequired: "5★ (500 IQ)", groups: ["A", "E"], role: "Exploration", effect: "Lets the Pokémon walk freely over water, lava, and chasms without taking burn damage."),
        WikiIQSkillEntry(id: "iq_absolute_mover", name: "Absolute Mover", iqRequired: "9★ (900 IQ)", groups: ["A", "C", "E", "J"], role: "Exploration", effect: "Smashes through dungeon walls while walking (at small Belly cost) to create instant shortcuts."),
        WikiIQSkillEntry(id: "iq_trap_seer", name: "Trap Seer", iqRequired: "3★ (250–300 IQ)", groups: ["D", "G"], role: "Exploration", effect: "Prevents the leader from triggering hidden traps when stepping onto them—reveals them safely instead!"),
        WikiIQSkillEntry(id: "iq_trap_buster", name: "Trap Buster", iqRequired: "4★ (350 IQ)", groups: ["C", "E", "I"], role: "Exploration", effect: "Chance to destroy a trap immediately when stepping on it."),
        WikiIQSkillEntry(id: "iq_concentrator", name: "Concentrator", iqRequired: "3★ (250 IQ)", groups: ["A", "C", "F", "H", "J"], role: "Combat", effect: "Boosts move accuracy by +1 stage at the cost of -1 Evasion. Amazing for Blizzard, Focus Blast, and Hydro Pump."),
        WikiIQSkillEntry(id: "iq_aggressor", name: "Aggressor", iqRequired: "4★ (350 IQ)", groups: ["C", "D"], role: "Combat", effect: "Raises Attack & Sp. Atk by +1 stage while lowering Defense & Sp. Def by -1 stage."),
        WikiIQSkillEntry(id: "iq_intimidator", name: "Intimidator", iqRequired: "4★ (350–400 IQ)", groups: ["A", "C", "E"], role: "Combat", effect: "Chance to make adjacent enemies cringe and completely lose their attack turn!"),
        WikiIQSkillEntry(id: "iq_gap_prober", name: "Gap Prober", iqRequired: "5★ (450–500 IQ)", groups: ["B", "F", "H"], role: "Combat", effect: "Allows ranged moves and thrown items to pass cleanly through teammates without hitting them!"),
        WikiIQSkillEntry(id: "iq_pierce_hurler", name: "Pierce Hurler", iqRequired: "8★ (800 IQ)", groups: ["C", "I"], role: "Combat", effect: "All thrown items pierce straight through walls, enemies, and teammates infinitely!"),
        WikiIQSkillEntry(id: "iq_pp_saver", name: "PP Saver", iqRequired: "3★ (250–300 IQ)", groups: ["B", "D", "F", "I", "J"], role: "Survival", effect: "Chance to use a move without consuming any PP—huge for 50–99F dungeons."),
        WikiIQSkillEntry(id: "iq_multitalent", name: "Multitalent", iqRequired: "6★ (600 IQ)", groups: ["B", "F", "H", "J"], role: "Survival", effect: "Adds +5 max PP to every single move in the Pokémon's moveset."),
        WikiIQSkillEntry(id: "iq_brick_tough", name: "Brick-Tough", iqRequired: "4★ (350–400 IQ)", groups: ["E", "H", "J"], role: "Survival", effect: "Permanently increases Max HP by +10 while enabled."),
        WikiIQSkillEntry(id: "iq_bodyguard", name: "Bodyguard", iqRequired: "3★ (250 IQ)", groups: ["A", "E", "H", "J"], role: "Support", effect: "Teammates automatically step in to absorb lethal hits aimed at low-HP allies."),
        WikiIQSkillEntry(id: "iq_nonsleeper", name: "Nonsleeper", iqRequired: "2★ (150 IQ)", groups: ["A", "D", "E", "G"], role: "Survival", effect: "Complete immunity to Sleep, Yawn, and Nightmare (shuts down Dark Void in Dark Crater!)."),
        WikiIQSkillEntry(id: "iq_quick_dodger", name: "Quick Dodger", iqRequired: "5★ (450 IQ)", groups: ["D", "G"], role: "Survival", effect: "Passively raises evasion against incoming attacks and thrown projectiles."),
        WikiIQSkillEntry(id: "iq_nontraitor", name: "Nontraitor", iqRequired: "1★ (100 IQ)", groups: ["A", "B", "F", "H", "J"], role: "Support", effect: "Prevents confused teammates from ever hitting allies—only enemies or empty tiles."),
        WikiIQSkillEntry(id: "iq_course_checker", name: "Course Checker", iqRequired: "0★ (10 IQ)", groups: ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"], role: "Support", effect: "AI checks for walls and teammates before firing ranged attacks."),
        WikiIQSkillEntry(id: "iq_exclusive_move", name: "Exclusive Move-User", iqRequired: "0★ (10 IQ)", groups: ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"], role: "Combat", effect: "Stops AI teammates from wasting turns with weak regular A-button attacks when moves have PP."),
        WikiIQSkillEntry(id: "iq_status_checker", name: "Status Checker", iqRequired: "1★ (50 IQ)", groups: ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"], role: "Support", effect: "Stops AI from spamming status moves on enemies that already have that status."),
        WikiIQSkillEntry(id: "iq_type_adv", name: "Type-Advantage Master", iqRequired: "2★ (150 IQ)", groups: ["A", "C", "D", "F"], role: "Combat", effect: "Boosts critical-hit rate dramatically when using super-effective moves."),
        WikiIQSkillEntry(id: "iq_nature_gifter", name: "Nature Gifter", iqRequired: "5★ (450 IQ)", groups: ["B", "H"], role: "Support", effect: "Eating berries or seeds shares their healing/stat effects with adjacent teammates!"),
        WikiIQSkillEntry(id: "iq_energy_saver", name: "Energy Saver", iqRequired: "3★ (250 IQ)", groups: ["B", "E", "G"], role: "Survival", effect: "Slows down Belly drain so you need far fewer Apples on 50–99F climbs."),
        WikiIQSkillEntry(id: "iq_item_master", name: "Item Master", iqRequired: "0★ (10 IQ)", groups: ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"], role: "Support", effect: "Allows teammates to use their held item automatically in emergencies."),
        WikiIQSkillEntry(id: "iq_item_catcher", name: "Item Catcher", iqRequired: "0★ (10 IQ)", groups: ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"], role: "Support", effect: "Teammates catch thrown items instead of taking damage if empty-handed."),
        WikiIQSkillEntry(id: "iq_house_avoider", name: "House Avoider", iqRequired: "4★ (350 IQ)", groups: ["B", "G", "H"], role: "Exploration", effect: "AI avoids stepping into Monster House rooms when wandering."),
        WikiIQSkillEntry(id: "iq_deep_breather", name: "Deep Breather", iqRequired: "6★ (600 IQ)", groups: ["E", "H"], role: "Survival", effect: "Restores 1 PP to a random move every time you advance to a new dungeon floor."),
        WikiIQSkillEntry(id: "iq_cheerleader", name: "Cheerleader", iqRequired: "2★ (150 IQ)", groups: ["B", "G", "H"], role: "Support", effect: "Raises the Attack & Sp. Atk of adjacent teammates passively by +1 stage."),
        WikiIQSkillEntry(id: "iq_shrewd_negotiator", name: "Shrewd Negotiator", iqRequired: "7★ (700 IQ)", groups: ["B", "G"], role: "Support", effect: "Discounts Kecleon Shop prices by 20% and increases sell prices!"),
        WikiIQSkillEntry(id: "iq_stair_explorer", name: "No-Charger", iqRequired: "5★ (450 IQ)", groups: ["C", "D", "F"], role: "Combat", effect: "Lets two-turn moves like SolarBeam, Sky Attack, and Razor Wind fire without charging (at extra PP cost).")
    ]

    static let traps: [WikiTrapEntry] = [
        WikiTrapEntry(id: "t_sticky", name: "Sticky Trap", danger: "High", effect: "Glues one random item in your Treasure Bag (even Reviver Seeds or Escape Orbs!), making it unusable.", counter: "Carry a Cleanse Orb, or equip Goggle Specs / Trap Seer IQ."),
        WikiTrapEntry(id: "t_grimy", name: "Grimy Trap", danger: "High", effect: "Turns a food item (Apple/Gummi) in your bag into Grimy Food.", counter: "Keep extra Big Apples; check suspicious tiles by swinging A-attack before stepping."),
        WikiTrapEntry(id: "t_ppzero", name: "PP-Zero Trap", danger: "High", effect: "Instantly drains one move's PP all the way to 0!", counter: "Carry Max Elixirs; swing A-attack to reveal traps on deep floors."),
        WikiTrapEntry(id: "t_summon", name: "Summon Trap", danger: "Extreme", effect: "Spawns 3–5 wild Pokémon surrounding you immediately (mini Monster House!).", counter: "Foe-Hold Orb, Petrify Orb, Warp Seed, or room-wide moves."),
        WikiTrapEntry(id: "t_explosion", name: "Explosion / Selfdestruct Trap", danger: "Extreme", effect: "Halves HP of everyone nearby and destroys adjacent walls and ground items!", counter: "Keep HP topped up above 60%; never drop precious items near unexplored tiles."),
        WikiTrapEntry(id: "t_pitfall", name: "Pitfall Trap", danger: "High", effect: "Leader falls to the next floor taking damage; if a teammate steps on it, they are sent out of the dungeon!", counter: "Switch leader or walk around revealed Pitfalls so teammates don't fall in."),
        WikiTrapEntry(id: "t_warp", name: "Warp Trap", danger: "Medium", effect: "Teleports the stepper to a random room on the floor, separating the team.", counter: "Switch teammate tactic to 'Wait There' or regroup with a Warp/Pure Seed."),
        WikiTrapEntry(id: "t_slumber", name: "Slumber Trap", danger: "Medium", effect: "Puts the stepper to Sleep for several turns.", counter: "Nonsleeper IQ skill, Chesto Berry, or Insomnia ability."),
        WikiTrapEntry(id: "t_poison", name: "Poison / Toxic Trap", danger: "Medium", effect: "Inflicts Poison or Badly Poisoned, blocking natural HP regeneration.", counter: "Pecha Berry, Heal Seed, or Steel/Poison typing."),
        WikiTrapEntry(id: "t_seal", name: "Seal Trap", danger: "Medium", effect: "Seals one move so it cannot be used for the rest of the floor.", counter: "Move to the next floor or use a Heal Seed to clear."),
        WikiTrapEntry(id: "t_trip", name: "Trip Trap", danger: "Medium", effect: "Knocks the stepper's held item onto the floor (can bounce into walls/water!).", counter: "Pick up your held item immediately before leaving the room."),
        WikiTrapEntry(id: "t_chestnut", name: "Chestnut / Spiked Tile", danger: "Low", effect: "Deals 10–20 fixed damage on contact.", counter: "Harmless at mid/high levels; watch out in Lv.1 dungeons like Destiny Tower!"),
        WikiTrapEntry(id: "t_spin", name: "Spin Trap", danger: "Low", effect: "Confuses the stepper for several turns.", counter: "Nontraitor IQ, Persim Berry, or step in place until cured."),
        WikiTrapEntry(id: "t_stealth", name: "Stealth Rock Trap", danger: "Medium", effect: "Deals Rock-type damage scaled by type weakness (hurts Fire/Ice/Flying/Bug badly!).", counter: "Heal up afterward if weak to Rock."),
        WikiTrapEntry(id: "t_pokemon", name: "Pokémon Trap", danger: "High", effect: "Transforms every item in the current room into wild enemies!", counter: "Pick up rare items in the room before exploring unchecked tiles."),
        WikiTrapEntry(id: "t_wonder", name: "Wonder Tile", danger: "Helpful", effect: "Resets ALL stat drops (and boosts) back to neutral! Always visible as a blue swirl.", counter: "Step on it after Leer/Screech/Intimidate—avoid it after eating a Violent Seed!")
    ]

    static let conditions: [WikiConditionEntry] = [
        WikiConditionEntry(id: "w_clear", name: "Clear", kind: "Weather", icon: "sparkles", effect: "Standard conditions—normal HP regen and move power.", tip: "Default weather on most floors."),
        WikiConditionEntry(id: "w_sunny", name: "Sunny (Drought)", kind: "Weather", icon: "sun.max.fill", effect: "Fire moves ×1.5, Water moves ×0.5, SolarBeam fires in 1 turn, prevents Freeze.", tip: "Watch out against Groudon—Water moves do half damage!"),
        WikiConditionEntry(id: "w_rain", name: "Rain (Drizzle)", kind: "Weather", icon: "cloud.rain.fill", effect: "Water moves ×1.5, Fire moves ×0.5, Thunder never misses, Swift Swim doubles speed.", tip: "Bring Electric/Grass moves for Kyogre and Surrounded Sea."),
        WikiConditionEntry(id: "w_sand", name: "Sandstorm", kind: "Weather", icon: "wind", effect: "Chips 5 HP every 10 turns & halts natural HP regen for non-Rock/Ground/Steel Pokémon.", tip: "Bring Oran Berries or a Rain/Sunny Orb on long desert floors."),
        WikiConditionEntry(id: "w_hail", name: "Hail", kind: "Weather", icon: "cloud.hail.fill", effect: "Chips 5 HP every 10 turns & halts HP regen for non-Ice Pokémon; Blizzard never misses!", tip: "Blizzard becomes an unstoppable room-clear in Hail."),
        WikiConditionEntry(id: "w_fog", name: "Fog", kind: "Weather", icon: "cloud.fog.fill", effect: "Electric moves deal 50% damage; obscures line of sight slightly.", tip: "Rely on non-Electric coverage in Foggy Forest."),
        WikiConditionEntry(id: "w_cloudy", name: "Cloudy", kind: "Weather", icon: "cloud.fill", effect: "Non-Normal moves lose 25% power (Normal moves hit at full strength).", tip: "Great for Skitty, Eevee, Munchlax, and Meowth!"),
        WikiConditionEntry(id: "w_snow", name: "Snow", kind: "Weather", icon: "snowflake", effect: "Boosts Ice-type movement speed by 1 stage.", tip: "Watch for fast Ice-types in Blizzard Island / Mt. Avalanche."),
        WikiConditionEntry(id: "s_sleep", name: "Sleep / Nightmare", kind: "Status", icon: "moon.zzz.fill", effect: "Cannot move or use items for several turns; Nightmare deals heavy damage on wake-up.", tip: "Nonsleeper IQ or Chesto Berry—and throw Sleep Seeds at EVERY boss!"),
        WikiConditionEntry(id: "s_petrified", name: "Petrified", kind: "Status", icon: "cube.fill", effect: "Completely frozen in place indefinitely until hit by an attack or item.", tip: "Foe-Hold Orbs & Stun Seeds lock down Monster Houses and bosses cleanly."),
        WikiConditionEntry(id: "s_confused", name: "Confused / Cross-Eyed", kind: "Status", icon: "tornado", effect: "Attacks and movement go in random directions; Cross-Eyed also hallucinates sprites.", tip: "Nontraitor IQ stops teammates from hitting you; X-Eye Seeds wreck bosses."),
        WikiConditionEntry(id: "s_perish", name: "Perish Song", kind: "Status", icon: "music.note", effect: "Causes instant KO after 3 turns regardless of HP!", tip: "Immediately eat a Heal Seed or step onto the stairs before the countdown hits 0!"),
        WikiConditionEntry(id: "s_poison", name: "Poison / Badly Poisoned", kind: "Status", icon: "drop.triangle.fill", effect: "Halts HP regeneration and drains HP periodically.", tip: "Cure with Pecha Berry, Heal Seed, or simply walk down the stairs."),
        WikiConditionEntry(id: "s_paralyze", name: "Paralyzed", kind: "Status", icon: "bolt.fill", effect: "Blocks attacks and slows movement.", tip: "Cheri Berry or Heal Seed—essential in Amp Plains."),
        WikiConditionEntry(id: "s_burn", name: "Burned", kind: "Status", icon: "flame.fill", effect: "Deals periodic HP damage and cuts physical Attack.", tip: "Rawst Berry or Heal Seed."),
        WikiConditionEntry(id: "s_embargo", name: "Embargo / Muzzled", kind: "Status", icon: "nosign", effect: "Embargo blocks item use; Muzzled blocks eating berries/seeds and mouth moves.", tip: "Switch floors or use a teammate to throw a Heal Seed.")
    ]

    static let explorerRanks: [WikiExplorerRankEntry] = [
        WikiExplorerRankEntry(id: 1, name: "Normal Rank", points: "0", bagSize: 16, bonus: "Starting Guild Apprentice rank"),
        WikiExplorerRankEntry(id: 2, name: "Bronze Rank", points: "100", bagSize: 24, bonus: "Bag expands to 24 slots!"),
        WikiExplorerRankEntry(id: 3, name: "Silver Rank", points: "300", bagSize: 32, bonus: "Bag expands to 32 slots + higher-rank jobs"),
        WikiExplorerRankEntry(id: 4, name: "Gold Rank", points: "1,600", bagSize: 40, bonus: "Bag expands to 40 slots + Sky-tier loot"),
        WikiExplorerRankEntry(id: 5, name: "Diamond Rank", points: "3,200", bagSize: 48, bonus: "MAX 48 Treasure Bag slots unlocked!"),
        WikiExplorerRankEntry(id: 6, name: "Super Rank", points: "5,000", bagSize: 48, bonus: "Unlocks higher Outlaw & Challenge Letters"),
        WikiExplorerRankEntry(id: 7, name: "Ultra Rank", points: "7,500", bagSize: 48, bonus: "More storage space at Duskull Bank / Kangaskhan"),
        WikiExplorerRankEntry(id: 8, name: "Hyper Rank", points: "10,500", bagSize: 48, bonus: "Increased Kangaskhan Storage capacity"),
        WikiExplorerRankEntry(id: 9, name: "Master Rank", points: "13,500", bagSize: 48, bonus: "Elite Explorer title + storage boost"),
        WikiExplorerRankEntry(id: 10, name: "Master ★", points: "17,000", bagSize: 48, bonus: "Explorers of Sky exclusive Master star tier"),
        WikiExplorerRankEntry(id: 11, name: "Master ★★", points: "21,000", bagSize: 48, bonus: "Explorers of Sky exclusive Master 2-star tier"),
        WikiExplorerRankEntry(id: 12, name: "Master ★★★", points: "25,000", bagSize: 48, bonus: "Explorers of Sky exclusive Master 3-star tier"),
        WikiExplorerRankEntry(id: 13, name: "Guildmaster Rank", points: "100,000", bagSize: 48, bonus: "Highest rank in Explorers of Sky — maximum 1,000 Storage!")
    ]

    static let legendaries: [WikiLegendaryGuideEntry] = [
        WikiLegendaryGuideEntry(id: 151, name: "Mew", dexID: 151, location: "Mystery Jungle 30F", requirement: "Seven Treasures Wonder Mail S", recruitNote: "Defeat at summit — high recruit odds with Golden Mask / Friend Bow."),
        WikiLegendaryGuideEntry(id: 251, name: "Celebi", dexID: 251, location: "Mystifying Forest 10F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Spawns as wild boss on 10F once you carry the Slab/Part."),
        WikiLegendaryGuideEntry(id: 249, name: "Lugia", dexID: 249, location: "Surrounded Sea B18F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Guaranteed spawn on B18F when Slab/Part is in your Treasure Bag."),
        WikiLegendaryGuideEntry(id: 250, name: "Ho-Oh", dexID: 250, location: "Mt. Mistral 19F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Post-game mountain dungeon; bring Rock/Water moves."),
        WikiLegendaryGuideEntry(id: 380, name: "Latias", dexID: 380, location: "Happy Outlook B19F / Spacial Rift B10F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Recruitable directly with Golden Mask / Friend Bow."),
        WikiLegendaryGuideEntry(id: 381, name: "Latios", dexID: 381, location: "Midnight Forest B24F / Deep Spacial Rift B5F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Bring Dragon/Ice moves and a Sleep Seed."),
        WikiLegendaryGuideEntry(id: 386, name: "Deoxys", dexID: 386, location: "Shimmer Hill 17F", requirement: "Carry Secret Slab or Mystery Part", recruitNote: "Spawns on 17F; changes form on recruitment."),
        WikiLegendaryGuideEntry(id: 491, name: "Darkrai", dexID: 491, location: "Crevice Cave B2F / Miracle Sea B3F / Spacial Rift B14F", requirement: "Post-Darkrai + Secret Slab / Mystery Part", recruitNote: "Negative base rate (-22%) — bring Golden Mask (+24%) + Lv.90+!"),
        WikiLegendaryGuideEntry(id: 144, name: "Articuno", dexID: 144, location: "Mt. Avalanche Peak (20F)", requirement: "Seven Treasures (Icy Flute)", recruitNote: "Auto-recruits or high recruit rate on rematch."),
        WikiLegendaryGuideEntry(id: 382, name: "Kyogre", dexID: 382, location: "Bottomless Sea Depth (B50F)", requirement: "Seven Treasures (Aqua-Monica)", recruitNote: "Bring Electric/Grass moves and Sleep Seeds."),
        WikiLegendaryGuideEntry(id: 383, name: "Groudon", dexID: 383, location: "Shimmer Desert Pit (10F)", requirement: "Seven Treasures (Terra Cymbal)", recruitNote: "Shortest Seven Treasures dungeon—easy to rematch!"),
        WikiLegendaryGuideEntry(id: 384, name: "Rayquaza", dexID: 384, location: "Sky Stairway Apex (50F)", requirement: "Seven Treasures (Sky Melodica)", recruitNote: "Ice Beam / Blizzard deals 4× damage."),
        WikiLegendaryGuideEntry(id: 485, name: "Heatran", dexID: 485, location: "Giant Volcano Peak (20F)", requirement: "Seven Treasures (Fiery Drum)", recruitNote: "4× weak to Ground; immune to Fire."),
        WikiLegendaryGuideEntry(id: 487, name: "Giratina", dexID: 487, location: "World Abyss Pit (B30F)", requirement: "Seven Treasures (Rock Horn)", recruitNote: "Recruitable after clearing World Abyss."),
        WikiLegendaryGuideEntry(id: 483, name: "Dialga", dexID: 483, location: "Temporal Pinnacle", requirement: "Post-Game Rematch", recruitNote: "100% auto-join when you defeat Dialga in a rematch!"),
        WikiLegendaryGuideEntry(id: 484, name: "Palkia", dexID: 484, location: "Spacial Rift Bottom", requirement: "Post-Game Rematch", recruitNote: "100% auto-join on rematch after clearing Dark Crater."),
        WikiLegendaryGuideEntry(id: 492, name: "Shaymin", dexID: 492, location: "Sky Peak Summit", requirement: "Complete Sky Peak Expedition", recruitNote: "Joins after summit; use Gracidea in dungeons for Sky Forme!"),
        WikiLegendaryGuideEntry(id: 385, name: "Jirachi", dexID: 385, location: "Star Cave Pit (B15F)", requirement: "Clear Special Episode 1", recruitNote: "Rematch in main story to recruit Jirachi.")
    ]

    static let extraMechanics: [MechanicGuideEntry] = [
        MechanicGuideEntry(
            id: "secret-bazaar",
            title: "Secret Bazaar & Secret Rooms",
            icon: "sparkles",
            summary: "Rare hidden stairs unlocked by Secret Stairs tiles — featuring Shedinja, Mime Jr., Swalot, and Lickilicky!",
            details: "On select post-game floors, a rare Hidden Stairs tile spawns (your Live Link X-Ray toggle lights it up as a sparkling violet-gold star!).\n\n• Secret Bazaar: Spend 100 Poké for Mime Jr.'s Spa (full HP/PP/Belly restore), Shedinja's Escape (leave keeping all loot), Lickilicky's Cleaning (unsticks every Sticky item), or Swalot's Grab Bag (random rare item!).\n• Secret Room: Contains Deluxe Treasure Boxes guarded by locked/hidden chambers.\n• Tip: Carry a Secret Slab/Mystery Part or team member with Hidden Stairs-boost exclusive gear to improve odds.",
            relatedLinks: ["Cleanse Orb", "Escape Orb", "X-Ray Specs"]
        ),
        MechanicGuideEntry(
            id: "monster-house-kecleon",
            title: "Monster Houses & Kecleon Shops",
            icon: "exclamationmark.triangle.fill",
            summary: "How to survive 15-enemy ambushes and safely browse (or rob!) Kecleon's dungeon carpet.",
            details: "MONSTER HOUSES:\n• Clues: A room packed with items/enemies on X-Ray Specs, or a suspiciously large empty room full of loot.\n• Best Turn-1 answers: Step 1 tile BACK into the hallway so only 1 enemy can hit you at a time, OR use a Foe-Hold Orb / Petrify Orb / Totter Orb / Pure Seed / Blizzard / Discharge!\n\nKECLEON SHOPS:\n• Always pay before stepping off the mat, or Level 90+ double-speed Kecleons spawn endlessly.\n• To safely steal & recruit Kecleon: Bring a Trawl Orb (stand right next to the stairs!), Golden Mask (+24%), Lv.90+ leader (+24%), and Fast Friend IQ (+1%) — that pushes Kecleon's -33.9% base rate into positive odds!",
            relatedLinks: ["Foe-Hold & Cleanse Orbs", "Escape, Luminous & Trawl Orbs", "Golden Mask / Amber Tear", "Kecleon"]
        ),
        MechanicGuideEntry(
            id: "croagunk-swap",
            title: "Croagunk's Swap Shop & Exclusive Items",
            icon: "arrow.triangle.2.circlepath",
            summary: "Upgrade 1★ & 2★ species-exclusive items into game-breaking 3★ relics.",
            details: "Inside Wigglytuff's Guild (lower floor), Croagunk trades 2 species-exclusive items (plus 150 Poké) for a higher-tier exclusive item for the same evolutionary line, or swaps any 2 unwanted exclusives for a random new one.\n\n• 1★ items give small stat boosts.\n• 2★ items give stronger stat or type bonuses.\n• 3★ items grant wild passive effects like absorbing an entire elemental type to heal HP (e.g. Pikachu's Volt Charm / Lucario's Aura Bow / Charizard's Charizard Torch)!\n• Exclusive items work simply by sitting in your Treasure Bag — you don't even have to hold them!",
            relatedLinks: ["Wonder Gummi", "Concealed Ruins"]
        ),
        MechanicGuideEntry(
            id: "link-moves",
            title: "Electivire's Link Shop & Move Combos",
            icon: "link.circle.fill",
            summary: "Chain up to 4 moves into a single devastating turn (with bonus EXP!).",
            details: "Linking moves at Electivire's Link Shop lets you fire 2–4 moves in a single turn for 150 Poké (or anytime inside a dungeon with a Link Box).\n\n• Classic combos: Screech/Leer + Multi-Hit (Fury Swipes / Bullet Seed), Agility/Tailwind + Attack, Defense Curl + Rollout, Focus Energy + Slash, Smokescreen + Quick Attack.\n• Bonus: Defeating an enemy with a linked move awards 1.5× EXP!\n• Watch Belly & PP: Linked moves drain Belly slightly faster and unlink if any move hits 0 PP.",
            relatedLinks: ["Max Elixir", "Ginseng", "Primal Dialga"]
        )
    ]
}

// MARK: - Rich Encyclopedia Sub-Views

struct WikiIQEncyclopediaView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var selectedGroup: String = "All"
    @State private var searchText: String = ""

    private let groupOptions = ["All", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]

    private var filteredSkills: [WikiIQSkillEntry] {
        PMDWikiEncyclopedia.iqSkills.filter { skill in
            let matchesGroup = (selectedGroup == "All") || skill.groups.contains(selectedGroup)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesQuery = q.isEmpty
                || skill.name.localizedCaseInsensitiveContains(q)
                || skill.effect.localizedCaseInsensitiveContains(q)
                || skill.role.localizedCaseInsensitiveContains(q)
            return matchesGroup && matchesQuery
        }
    }

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(t.secondaryText)
                        TextField("Search IQ skills (e.g. Fast Friend, Trap Seer)...", text: $searchText)
                            .foregroundColor(t.primaryText)
                    }
                    .padding(10)
                    .background(t.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder.opacity(0.45), lineWidth: 1))

                    Menu {
                        ForEach(groupOptions, id: \.self) { g in
                            Button(g == "All" ? "All Groups (A–J)" : "IQ Group \(g)") {
                                selectedGroup = g
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedGroup == "All" ? "Group: All" : "Group \(selectedGroup)")
                                .font(.caption.bold())
                            Image(systemName: "chevron.down")
                                .font(.caption2.bold())
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(t.gold, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundColor(t.inkText)
                    }
                }

                // IQ Groups A-J Summary
                VStack(alignment: .leading, spacing: 8) {
                    Label("IQ Groups A–J", systemImage: "brain.head.profile")
                        .font(.headline)
                        .foregroundColor(t.gold)
                    ForEach(PMDWikiEncyclopedia.allIQGroups.filter { selectedGroup == "All" || $0.id == selectedGroup }) { grp in
                        Button {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedGroup = (selectedGroup == grp.id) ? "All" : grp.id
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(grp.group)
                                        .font(.subheadline.bold())
                                        .foregroundColor(t.primaryText)
                                    Spacer()
                                    Text(selectedGroup == grp.id ? "Filtered ✓" : "Filter")
                                        .font(.caption2.bold())
                                        .foregroundColor(selectedGroup == grp.id ? t.gold : t.accent)
                                }
                                Text("Notable: \(grp.notableMembers)")
                                    .font(.caption)
                                    .foregroundColor(t.secondaryText)
                                Text("Standouts: \(grp.standoutSkills)")
                                    .font(.caption.bold())
                                    .foregroundColor(t.accent)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(t.panelSurface.opacity(0.65), in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .pmdCard()

                // Searchable IQ Skills List
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("IQ Skills (\(filteredSkills.count))", systemImage: "star.fill")
                            .font(.headline)
                            .foregroundColor(t.gold)
                        Spacer()
                    }
                    ForEach(filteredSkills) { skill in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(skill.name)
                                    .font(.subheadline.bold())
                                    .foregroundColor(t.primaryText)
                                Spacer()
                                Text(skill.iqRequired)
                                    .font(.caption2.bold())
                                    .foregroundColor(t.gold)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(t.innerBezel.opacity(0.75), in: Capsule())
                            }
                            Text(skill.effect)
                                .font(.caption)
                                .foregroundColor(t.secondaryText)
                            HStack(spacing: 6) {
                                Text(skill.role)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(t.inkText)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(t.accent, in: Capsule())
                                Text("Groups: \(skill.groups.joined(separator: ", "))")
                                    .font(.caption2.bold())
                                    .foregroundColor(t.secondaryText)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(t.panelSurface.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .pmdCard()
            }
            .padding()
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle("IQ Groups & Skills")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WikiTrapsAndConditionsView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var mode: Int = 0
    @State private var searchText: String = ""

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Section", selection: $mode) {
                    Text("Dungeon Traps (\(PMDWikiEncyclopedia.traps.count))").tag(0)
                    Text("Weather & Status (\(PMDWikiEncyclopedia.conditions.count))").tag(1)
                }
                .pickerStyle(.segmented)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(t.secondaryText)
                    TextField(mode == 0 ? "Search traps (Sticky, Pitfall, Summon)..." : "Search weather or status...", text: $searchText)
                        .foregroundColor(t.primaryText)
                }
                .padding(10)
                .background(t.cardBackground, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(t.cardBorder.opacity(0.45), lineWidth: 1))

                let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

                if mode == 0 {
                    let list = PMDWikiEncyclopedia.traps.filter {
                        q.isEmpty || $0.name.localizedCaseInsensitiveContains(q) || $0.effect.localizedCaseInsensitiveContains(q) || $0.counter.localizedCaseInsensitiveContains(q)
                    }
                    ForEach(list) { trap in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(trap.name)
                                    .font(.headline)
                                    .foregroundColor(t.primaryText)
                                Spacer()
                                Text(trap.danger)
                                    .font(.caption2.bold())
                                    .foregroundColor(dangerColor(trap.danger))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(dangerColor(trap.danger).opacity(0.18), in: Capsule())
                            }
                            Text(trap.effect)
                                .font(.subheadline)
                                .foregroundColor(t.primaryText.opacity(0.92))
                            Label("Counter: \(trap.counter)", systemImage: "shield.checkered")
                                .font(.caption.bold())
                                .foregroundColor(t.accent)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pmdCard()
                    }
                } else {
                    let list = PMDWikiEncyclopedia.conditions.filter {
                        q.isEmpty || $0.name.localizedCaseInsensitiveContains(q) || $0.effect.localizedCaseInsensitiveContains(q) || $0.tip.localizedCaseInsensitiveContains(q)
                    }
                    ForEach(list) { cond in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Image(systemName: cond.icon)
                                    .foregroundColor(cond.kind == "Weather" ? t.gold : t.accent)
                                Text(cond.name)
                                    .font(.headline)
                                    .foregroundColor(t.primaryText)
                                Spacer()
                                Text(cond.kind)
                                    .font(.caption2.bold())
                                    .foregroundColor(t.secondaryText)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(t.panelSurface, in: Capsule())
                            }
                            Text(cond.effect)
                                .font(.subheadline)
                                .foregroundColor(t.primaryText.opacity(0.92))
                            Text("Tip: \(cond.tip)")
                                .font(.caption.bold())
                                .foregroundColor(t.gold)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .pmdCard()
                    }
                }
            }
            .padding()
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle("Traps, Weather & Status")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func dangerColor(_ danger: String) -> Color {
        switch danger {
        case "Extreme": return .red
        case "High":    return .orange
        case "Medium":  return .yellow
        case "Helpful": return .green
        default:        return .cyan
        }
    }
}

struct WikiLegendariesAndRanksView: View {
    let onNavigate: (WikiArticleTarget) -> Void
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @State private var mode: Int = 0

    var body: some View {
        let t = themeMgr.current
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Picker("View", selection: $mode) {
                    Text("Legendaries & Treasures").tag(0)
                    Text("Explorer Ranks & Bag").tag(1)
                }
                .pickerStyle(.segmented)

                if mode == 0 {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Secret Slab / Mystery Part & Seven Treasures", systemImage: "crown.fill")
                            .font(.headline)
                            .foregroundColor(t.gold)
                        Text("Keep either the Secret Slab or Mystery Part inside your Treasure Bag to unlock hidden legendary spawns. Tap any legendary below to open its Pokédex page.")
                            .font(.caption)
                            .foregroundColor(t.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pmdCard()

                    ForEach(PMDWikiEncyclopedia.legendaries) { leg in
                        Button {
                            if let target = PMDWikiDatabase.resolveArticle(named: leg.name) {
                                onNavigate(target)
                            }
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                CachedPokemonPortrait(dexID: leg.dexID, fallbackSymbol: "sparkles", size: 52)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(leg.name)
                                            .font(.headline)
                                            .foregroundColor(t.primaryText)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption.bold())
                                            .foregroundColor(t.secondaryText)
                                    }
                                    Text(leg.location)
                                        .font(.caption.bold())
                                        .foregroundColor(t.gold)
                                    Text("Unlock: \(leg.requirement)")
                                        .font(.caption)
                                        .foregroundColor(t.accent)
                                    Text(leg.recruitNote)
                                        .font(.caption)
                                        .foregroundColor(t.secondaryText)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .pmdCard()
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Explorer Ranks & Bag Capacity", systemImage: "rosette")
                            .font(.headline)
                            .foregroundColor(t.gold)
                        ForEach(PMDWikiEncyclopedia.explorerRanks) { rank in
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(rank.name)
                                        .font(.subheadline.bold())
                                        .foregroundColor(t.primaryText)
                                    Text(rank.bonus)
                                        .font(.caption)
                                        .foregroundColor(t.secondaryText)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(rank.points) pts")
                                        .font(.caption.bold().monospacedDigit())
                                        .foregroundColor(t.gold)
                                    Text("Bag: \(rank.bagSize)")
                                        .font(.caption2.bold())
                                        .foregroundColor(t.accent)
                                }
                            }
                            .padding(10)
                            .background(t.panelSurface.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .pmdCard()
                }
            }
            .padding()
        }
        .background(PMDAtmosphericBackground())
        .navigationTitle("Legendaries & Ranks")
        .navigationBarTitleDisplayMode(.inline)
    }
}
