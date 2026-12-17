import json, urllib.request, concurrent.futures, os

os.makedirs("Sources", exist_ok=True)
print("Fetching 493 Pokemon dataset...")
pokemon_list = []

def fetch_poke(dex_id):
    url = f"https://pokeapi.co/api/v2/pokemon/{dex_id}"
    req = urllib.request.Request(url, headers={"User-Agent": "PMDSkyHelper-Builder/2.5"})
    with urllib.request.urlopen(req, timeout=15) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    name = data["species"]["name"].replace("-", " ").title()
    fixes = {
        "Nidoran F": "Nidoran♀", "Nidoran M": "Nidoran♂", "Mr Mime": "Mr. Mime",
        "Ho Oh": "Ho-Oh", "Mime Jr": "Mime Jr.", "Porygon Z": "Porygon-Z",
        "Deoxys Normal": "Deoxys", "Wormadam Plant": "Wormadam", "Giratina Altered": "Giratina",
        "Shaymin Land": "Shaymin"
    }
    name = fixes.get(name, name)
    types = [t["type"]["name"].capitalize() for t in sorted(data["types"], key=lambda x: x["slot"])]
    stats = {s["stat"]["name"]: s["base_stat"] for s in data["stats"]}
    t1 = types[0]
    iq_map = {
        "Electric": "D", "Grass": "H", "Fire": "C", "Water": "E",
        "Psychic": "F", "Ghost": "F", "Dark": "D", "Dragon": "A",
        "Fighting": "C", "Steel": "E", "Rock": "E", "Ground": "E",
        "Ice": "B", "Normal": "G", "Bug": "D", "Poison": "F", "Flying": "D"
    }
    iq_group = iq_map.get(t1, "A")
    secret_slab_legends = {150, 151, 243, 244, 245, 249, 250, 251, 380, 381, 385, 386, 491}
    base_rate = 8.2
    recruit_note = "Standard dungeon recruitment when defeated adjacent to the team leader."
    if dex_id in secret_slab_legends:
        base_rate = -10.0
        recruit_note = "Secret Legend: Must carry Secret Slab or Mystery Part in your Treasure Bag for this Pokémon to spawn on its target dungeon floor."
    elif dex_id in {144, 145, 146, 377, 378, 379, 382, 383, 384, 480, 481, 482, 483, 484, 485, 486, 487, 488, 490, 492}:
        base_rate = 50.0
        recruit_note = "Guardian / Story Legend: Recruited via post-game boss rematch, Challenge Letter dungeon, or Special Episode event."
    elif dex_id == 352:
        base_rate = -33.9
        recruit_note = "Kecleon Shop Thief Encounter: Requires a Lv. 90+ Leader (+24%) holding a Golden Mask or Amber Tear (+24%) with Fast Friend (+1%) to reach 15.1% odds."
    elif dex_id == 493:
        base_rate = 0.0
        recruit_note = "Not normally obtainable in Explorers of Sky without Wonder Mail S or ROM patches."
    return {
        "id": dex_id, "name": name, "types": types, "iqGroup": iq_group,
        "hp": stats.get("hp", 50), "atk": stats.get("attack", 50), "def": stats.get("defense", 50),
        "spAtk": stats.get("special-attack", 50), "spDef": stats.get("special-defense", 50),
        "spd": stats.get("speed", 50), "baseRecruitRate": base_rate,
        "recruitNote": recruit_note, "dataSource": "pokeapi-gen1-4", "isFallback": False
    }

with concurrent.futures.ThreadPoolExecutor(max_workers=24) as ex:
    futures = {ex.submit(fetch_poke, i): i for i in range(1, 494)}
    for fut in concurrent.futures.as_completed(futures):
        try:
            pokemon_list.append(fut.result())
        except Exception as exc:
            did = futures[fut]
            print(f"Warning: failed to fetch dex #{did}: {exc}")
            pokemon_list.append({
                "id": did, "name": f"Pokemon #{did}", "types": ["Normal"],
                "iqGroup": "A", "hp": 60, "atk": 60, "def": 60,
                "spAtk": 60, "spDef": 60, "spd": 60,
                "baseRecruitRate": 8.0,
                "recruitNote": "Fallback placeholder entry (PokeAPI fetch failed; unverified for Explorers of Sky).",
                "dataSource": "fallback", "isFallback": True
            })

pokemon_list.sort(key=lambda x: x["id"])
with open("Sources/pmd_pokedex_493.json", "w", encoding="utf-8") as f:
    json.dump(pokemon_list, f, ensure_ascii=False)
print(f"Bundled {len(pokemon_list)} Pokemon entries.")