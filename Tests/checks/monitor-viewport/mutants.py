"""Mutants of MonitorViewport.swift (iOSClient): each changes it in one place and must make the check (main.swift)
fail. usage: mutants.py"""
import os, subprocess
SP = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(SP, "..", "..", ".."))   # the repository
OUT = os.path.join(ROOT, ".build", "checks", "monitor-viewport")
os.makedirs(OUT, exist_ok=True)
SRC = os.path.join(ROOT, "iOSClient/MonitorViewport.swift")
orig = open(SRC).read()
MUTANTS = [
    ("a monitor's facts say phone", "phone: false)", "phone: true)"),
    ("the sides the other way round", "Facts(pixelWidth: side(pixels.width), pixelHeight: side(pixels.height),", "Facts(pixelWidth: side(pixels.height), pixelHeight: side(pixels.width),"),
    ("pixels not held to 32768", "Int(min(max(v.rounded(), 1), 32768)) : 1", "Int(max(v.rounded(), 1)) : 1"),
    ("pixels not held to 1", "Int(min(max(v.rounded(), 1), 32768)) : 1", "Int(min(v.rounded(), 32768)) : 1"),
    ("pixels cut, not rounded", "Int(min(max(v.rounded(), 1), 32768)) : 1", "Int(min(max(v, 1), 32768)) : 1"),
    ("a side that is no number is 32768", "Int(min(max(v.rounded(), 1), 32768)) : 1", "Int(min(max(v.rounded(), 1), 32768)) : 32768"),
    ("a scale under 1 goes out", "Double(min(max($0, 1), 4)) : 1 } ?? 1", "Double(min($0, 4)) : 1 } ?? 1"),
    ("a scale over 4 goes out", "Double(min(max($0, 1), 4)) : 1 } ?? 1", "Double(max($0, 1)) : 1 } ?? 1"),
    ("a scale that is no number is 4", "Double(min(max($0, 1), 4)) : 1 } ?? 1", "Double(min(max($0, 1), 4)) : 4 } ?? 1"),
    ("no scale reported is 2x", "Double(min(max($0, 1), 4)) : 1 } ?? 1", "Double(min(max($0, 1), 4)) : 1 } ?? 2"),
    ("the room the device's beside a monitor", "        monitor ?? device\n", "        device ?? monitor\n"),
    ("no room without a monitor", "        monitor ?? device\n", "        monitor\n"),
]
caught = 0
for name, old, new in MUTANTS:
    if orig.count(old) != 1:
        print(f"{name}: NOT APPLIED (pattern found {orig.count(old)} times)"); continue
    src = os.path.join(OUT, "MonitorViewport.swift")
    open(src, "w").write(orig.replace(old, new, 1))
    exe = os.path.join(OUT, "mutant")
    if os.path.exists(exe): os.remove(exe)
    subprocess.run(["swiftc", "-O", src, os.path.join(SP, "main.swift"), "-o", exe], capture_output=True, text=True)
    if not os.path.exists(exe): print(f"{name}: did not compile"); continue
    out = subprocess.run([exe], capture_output=True, text=True).stdout
    fl = [l for l in out.splitlines() if l.startswith("FAIL")]
    print(f"{name}: {'caught (' + fl[0][5:70] + ')' if fl else 'NOT CAUGHT'}")
    caught += bool(fl)
print(f"mutants caught: {caught} of {len(MUTANTS)}")
raise SystemExit(0 if caught == len(MUTANTS) else 1)
