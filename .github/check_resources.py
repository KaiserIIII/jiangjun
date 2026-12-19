"""Run at the repository root. This checks paths and UIDs without importing assets."""
from pathlib import Path
import re
import subprocess


root = Path("将军模拟器")
project = root / "project.godot"
tracked = set(subprocess.check_output(["git", "ls-files", "-z"]).decode("utf-8").split("\0"))
main = re.search(r'^run/main_scene="([^"]+)"', project.read_text(encoding="utf-8"), re.M)
if not main:
    raise SystemExit("Missing run/main_scene in project.godot")

scenes = sorted(root.rglob("*.tscn"))
matches = []
errors = []
references = 0
for path in [project, *scenes, *sorted(root.rglob("*.gd"))]:
    if "addons" in path.parts:
        continue
    lines = path.read_text(encoding="utf-8-sig").splitlines()
    if path.suffix == ".tscn" and lines and f'uid="{main[1]}"' in lines[0]:
        matches.append(path)
    for number, line in enumerate(lines, 1):
        if line.lstrip().startswith("#"):
            continue
        # Only literal file paths can be resolved without running the game.
        for target in re.findall(r"""["']\*?res://([^"']+\.\w+)["']""", line):
            if "%" in target or "{" in target:
                continue
            references += 1
            if (root / target).as_posix() not in tracked:
                errors.append(f"{path}:{number} missing or wrong case: {target}")

if main[1].startswith("uid://") and len(matches) != 1:
    errors.append(f"Expected one main scene for {main[1]}, found {len(matches)}")
elif not main[1].startswith(("uid://", "res://")):
    errors.append("Unrecognized main scene reference")
if errors:
    raise SystemExit("\n".join(errors))
print(f"Checked {len(scenes)} scenes and {references} literal resource paths. Main scene: {main[1]}")
