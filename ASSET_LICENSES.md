# Asset licences

One row per downloaded asset, added on the day it is downloaded. No row, no import.

| File | Author | Source URL | Licence | Date | Notes |
|---|---|---|---|---|---|
| Clips in `game/assets/player.glb` and `hollow.glb` | Quaternius, Universal Animation Library 1 and 2 (Standard) | https://quaternius.com/packs/universalanimationlibrary.html | CC0 1.0 (`License.txt` in both downloads) | found on this machine 2026-12-25; files dated 2026-06-17 | Retargeted by `scripts/blender/game_characters.py` |
| Body, skin, eyes, eyebrow001, short02 hair, male_casualsuit02, shoes01 in the same files | MakeHuman community, through MPFB | https://static.makehumancommunity.org/mpfb.html | CC0 1.0 (stated in each clothes and hair file) | installed 2026-12-04; used 2026-12-25 | Clothes recoloured; skirt, belt and sword are our own |
| `game/assets/shore/`: cliff (namaqualand_cliff_02), boulder (namaqualand_boulder_04), driftwood (dead_tree_trunk_02) | Dario Barresi, Rico Cilliers, Jenelle van Heerden, through Poly Haven | https://polyhaven.com/models | CC0 1.0 (https://polyhaven.com/license) | 2026-12-25 | Fetched by `scripts/assets/fetch_polyhaven.py`; cut down and greyed by `scripts/blender/shore_kit.py` |
| Same folder: rock_a, rock_b (rock_moss_set_01), fire_pit (stone_fire_pit) | Kless Gyzen, Sebastian Platen, through Poly Haven | https://polyhaven.com/models | CC0 1.0 | 2026-12-25 | Same scripts |
| Same folder: pier (modular_wooden_pier), barrel (wine_barrel_01), crate (wooden_crate_01), bucket (wooden_bucket_01), lantern (wooden_lantern_01) | Rico Cilliers, James Ray Cock, through Poly Haven | https://polyhaven.com/models | CC0 1.0 | 2026-12-25 | Same scripts |
| Same folder: ship (dutch_ship_medium) | James Ray Cock, Rico Cilliers, Nicolò Zubbini, through Poly Haven | https://polyhaven.com/a/dutch_ship_medium | CC0 1.0 | 2026-12-25 | Same scripts |
| Same folder: shingle (ganges_river_pebbles), sand (damp_beach_sand), wood on our rowboat and logs (wood_planks_grey), sky.hdr (kloppenheim_07_puresky) | Poly Haven; see each asset page for its author | https://polyhaven.com/textures, https://polyhaven.com/hdris | CC0 1.0 | 2026-12-25 | rowboat, fire_logs, grass and ground models are our own |
| `game/assets/mage.glb`, `mage_f.glb`, `player_f.glb`: clips, body, eyes, brows, suit and shoes as in `player.glb` | Quaternius; MakeHuman community, through MPFB | https://static.makehumancommunity.org/mpfb.html | CC0 1.0 (stated in each asset file) | installed 2026-12-04; used 2026-12-25 | Robe, hood, sleeves, sash and wool textures are ours (`scripts/blender/mage_outfit.py`) |
| Hair short02, long01, ponytail01, afro01 (player), ponytail01 (Oda), short04 (scribe) | MakeHuman community, through MPFB | https://static.makehumancommunity.org/mpfb.html | CC0 1.0 (stated in each hair file) | installed 2026-12-04; used 2026-12-25 | Greyed; the game gives the colour |
| `game/assets/oda.glb`, `scribe.glb`, `game/assets/skins/`: bodies, young and old skins | MakeHuman community, through MPFB; clips by Quaternius | https://static.makehumancommunity.org/mpfb.html | CC0 1.0 (stated in each skin file) | installed 2026-12-04; used 2026-12-25 | Shawl, apron and robes are ours |
| `game/assets/chapter1/*.glb` (house, house front, oath house, bowl, plate) | this project | `scripts/blender/room_kit.py` | ours | 2026-12-25 | Wood and stone reuse the Poly Haven textures of the shore |
| `game/assets/chapter1/*.wav` (bell, fire, sea, burn, murmur) | this project | `scripts/audio/make_sounds.py` | ours | 2026-12-25 | Made from noise and sine waves |
| `game/assets/sword.glb`, `game/assets/wand.glb` | this project | `scripts/blender/sword_kit.py`, `wand_kit.py` | ours | 2026-12-25 | No outside source |
