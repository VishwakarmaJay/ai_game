"""Set every texture under game/assets to GPU compression with mipmaps. Run after importing new assets, then import again.
Godot only does this by itself when a texture is first used in the editor. Uncompressed ground textures cost 8 ms a frame."""
import pathlib

changed = 0
for path in (pathlib.Path(__file__).parents[2] / "game/assets").rglob("*.import"):
    old = path.read_text("utf8")
    if 'importer="texture"' not in old or path.name.startswith("sky"):
        continue
    new = old.replace("compress/mode=0", "compress/mode=2").replace("mipmaps/generate=false", "mipmaps/generate=true")
    if any(word in path.name.lower() for word in ("normal", "nor_gl")):
        new = new.replace("compress/normal_map=0", "compress/normal_map=1")
    if new != old:
        path.write_text(new, "utf8", newline="\n")
        changed += 1
print(f"{changed} textures changed")
