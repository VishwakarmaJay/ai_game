"""Download the CC0 Poly Haven files the shore is built from. Usage: python fetch_polyhaven.py [target folder]
Files go to tools/downloads/polyhaven (not in Git). Each one is checked against the MD5 that Poly Haven publishes."""
import concurrent.futures as cf, hashlib, json, pathlib, sys, urllib.request

MODELS = {"namaqualand_cliff_02": "2k", "namaqualand_boulder_04": "1k", "rock_moss_set_01": "1k",
          "stone_fire_pit": "1k", "modular_wooden_pier": "1k", "wine_barrel_01": "1k", "wooden_crate_01": "1k",
          "wooden_bucket_01": "1k", "wooden_lantern_01": "1k", "dead_tree_trunk_02": "1k", "dutch_ship_medium": "1k"}
TEXTURES = {"ganges_river_pebbles": "2k", "damp_beach_sand": "1k", "wood_planks_grey": "1k"}
SKIES = {"kloppenheim_07_puresky": "2k"}
OUT = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).parents[2] / "tools/downloads/polyhaven").resolve()


def get(url):
    if not url.startswith(("https://api.polyhaven.com/", "https://dl.polyhaven.org/")):
        raise ValueError(f"unexpected address {url}")
    return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "asset-fetch/1.0"}), timeout=60).read()


def files(name, size, kind):
    info = json.loads(get(f"https://api.polyhaven.com/files/{name}"))
    if kind == "model":
        g = info["gltf"][size]["gltf"]
        return [(f"{name}/{name}.gltf", g), *((f"{name}/{p}", f) for p, f in g["include"].items())]
    if kind == "sky":
        return [(f"{name}/{name}.hdr", info["hdri"][size]["hdr"])]
    return [(f"{name}/{m}.jpg", info[m][size]["jpg"]) for m in ("Diffuse", "nor_gl", "arm")]


def save(item):
    path, f = (OUT / item[0]).resolve(), item[1]
    if OUT not in path.parents:
        raise ValueError(f"path leaves the folder: {item[0]}")
    if path.exists() and hashlib.md5(path.read_bytes()).hexdigest() == f["md5"]:
        return 0
    data = get(f["url"])
    if hashlib.md5(data).hexdigest() != f["md5"]:
        raise ValueError(f"wrong checksum: {item[0]}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return len(data)


with cf.ThreadPoolExecutor(8) as pool:
    want = [(n, s, k) for d, k in ((MODELS, "model"), (TEXTURES, "texture"), (SKIES, "sky")) for n, s in d.items()]
    todo = [f for group in pool.map(lambda w: files(*w), want) for f in group]
    print(f"{len(todo)} files checked, {sum(pool.map(save, todo)) / 1e6:.1f} MB downloaded to {OUT}")
