"""Build test assets in Blender, export, validate, import into Godot and test them. Run: python tests/bridge/run.py"""
import os, pathlib, re, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
HERE = pathlib.Path(__file__).resolve().parent; ROOT = HERE.parents[1]
BLENDER = os.environ.get("BLENDER_EXE", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
GODOT = os.environ.get("GODOT", str(ROOT / "tools/godot/Godot_v4.8-stable_win64_console.exe"))
ASSETS, OUT = HERE / "assets", HERE / "out"; ASSETS.mkdir(exist_ok=True); OUT.mkdir(exist_ok=True)

def run(label, *cmd, expect=0, scan=False):
    t = time.time()
    p = subprocess.run([str(c) for c in cmd], cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=120)
    log = p.stdout + p.stderr; (OUT / f"{label}.log").write_text(log, "utf-8")
    ok = p.returncode == expect and not (scan and re.search(r"^\s*(SCRIPT ERROR|ERROR|Parse Error):", log, re.M))
    print(f"{'PASS' if ok else 'FAIL'}  {label}  {time.time() - t:.1f}s")
    if not ok: sys.exit(log[-3000:])
    return log

bl = lambda *a: (BLENDER, "-b", "--factory-startup", "--python-exit-code", "1", *a)
tool = lambda blend, name, *a, flag=(): (sys.executable, ".claude/skills/blender-core/scripts/run_in_blender.py", "--blend", blend, "--tool", name, *flag, "--", *a)
check = lambda f, *lim: bl("-P", "scripts/blender/validate_glb.py", "--", ASSETS / f, *lim)

def crate():
    run("crate-make", *bl("-P", HERE / "make_crate.py", "--", OUT / "crate.blend"))
    run("crate-qa", *tool(OUT / "crate.blend", "qa_check", "--objects", "SM_Crate", "--profile", "game", flag=("--require-pass",)))
    run("crate-export", *tool(OUT / "crate.blend", "export_asset", "--preset", "godot", "--objects", "SM_Crate", "Crate-convcolonly", "--out", ASSETS / "crate.glb"))
    run("crate-validate", *check("crate.glb", 3000, 80, 1024))

def human():
    run("human-make", *bl("-P", "scripts/blender/mpfb_human.py", "--", ASSETS / "human.glb"))
    run("human-validate", *check("human.glb", 35000, 80, 2048))

def rigify():
    run("rigify-make", *bl("-P", HERE / "make_rigify.py", "--", OUT / "rigify.blend"))
    run("rigify-clean", *bl(OUT / "rigify.blend", "-P", "scripts/blender/clean_skeleton.py", "--", ASSETS / "rigify.glb", "rig", "metarig", "body", "Walk-loop"))

with ThreadPoolExecutor(3) as pool:                 # independent, headless and CPU-only
    for job in [pool.submit(f) for f in (crate, human, rigify)]: job.result()
run("retarget", *bl("-P", "scripts/blender/retarget.py", "--", ASSETS / "rigify.glb", ASSETS / "human.glb", ASSETS / "human_walk.glb", "Walk-loop"))
run("walk-validate", *check("human_walk.glb", 35000, 80, 2048))
run("godot-import", GODOT, "--headless", "--path", HERE, "--import", scan=True)
test = (GODOT, "--headless", "--path", HERE, "--script", "res://tests/test_runner.gd")
print(re.search(r"Results:.*", run("godot-test", *test, scan=True))[0])
run("godot-test-can-fail", *test, "--", "--break", expect=1)
