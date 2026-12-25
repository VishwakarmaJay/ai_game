"""Run the Godot benchmark full screen. Needs tests/bridge/run.py first (it builds the walking human).
python tests/benchmark/run.py [name] [variants] [seconds]   e.g. run.py soak profile_b 180"""
import json, os, pathlib, re, shutil, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent; ROOT = HERE.parents[1]
GODOT = os.environ.get("GODOT", str(ROOT / "tools/godot/Godot_v4.8-stable_win64_console.exe"))
name, variants, seconds = (sys.argv[1:] + ["quick", "profile_a,profile_b,profile_c", "5"][len(sys.argv) - 1:])[:3]
OUT = HERE / "out"; OUT.mkdir(exist_ok=True); (HERE / "assets").mkdir(exist_ok=True)
shutil.copy(ROOT / "tests/bridge/assets/human_walk.glb", HERE / "assets")
subprocess.run([GODOT, "--headless", "--path", str(HERE), "--import"], check=True, capture_output=True, timeout=120)
smi_log = OUT / f"{name}_gpu.csv"; result = OUT / f"{name}.json"; result.unlink(missing_ok=True)
fields = "memory.used,power.draw,temperature.gpu,clocks.gr,utilization.gpu"
with smi_log.open("w") as f:
    smi = subprocess.Popen(["nvidia-smi", f"--query-gpu={fields}", "--format=csv,noheader,nounits", "-l", "1"], stdout=f)
    try:
        p = subprocess.run([GODOT, "--path", str(HERE), "--", f"variants={variants}", f"seconds={seconds}", f"out={result.as_posix()}", f"shot={OUT.as_posix()}"],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=900)
    finally: smi.terminate()
errors = [l for l in (p.stdout + p.stderr).splitlines() if re.match(r"\s*(SCRIPT ERROR|ERROR)", l)]
if errors or not result.exists(): sys.exit("\n".join(errors[:10]) or "no result written")
data = json.loads(result.read_text()); print(data["gpu"], data["window"], data["method"])
print(f"{'variant':14}{'fps':>6}{'ms':>7}{'1% low':>8}{'worst':>7}{'gpu ms':>8}{'VRAM MB':>9}{'draws':>7}{'tris':>10}")
for r in data["results"]:
    print(f"{r['variant']:14}{1000/r['median_ms']:6.0f}{r['median_ms']:7.1f}{r['low_1pct_fps']:8.0f}{r['worst_ms']:7.1f}{r['gpu_ms']:8.1f}{r['vram_mb']:9.0f}{r['draw_calls']:7.0f}{r['triangles']:10.0f}")
rows = [[float(x) if re.match(r"\s*[\d.]+\s*$", x) else 0 for x in l.split(",")] for l in smi_log.read_text().splitlines() if l.count(",") == 4]
print("nvidia-smi peak: {:.0f} MB, {:.0f} W, {:.0f} C; last clock {:.0f} MHz".format(*(max(c) for c in list(zip(*rows))[:3]), rows[-1][3]))
