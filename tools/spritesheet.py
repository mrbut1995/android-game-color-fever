#!/usr/bin/env python3
"""Spritesheet + frame-animation helper (instruction R4/R5). Stdlib only (PNG packing needs Pillow).

  python tools/spritesheet.py inspect assets/images/hero_sheet.png --frame 16x16        # size, grid, suggestions
  python tools/spritesheet.py placeholder characters/hero --frame 16x16 --cols 4 --rows idle_down,walk_down,idle_up,walk_up --role player
        -> assets/images-placeholder/characters/hero_sheet.svg + data/animations/specs/hero_frames.json (+ manifest row)
  python tools/spritesheet.py pack characters/slime --frame 16x16 --cols 2 a_00.svg a_01.svg      # SVG frames -> one sheet (PNG frames: Pillow)
  python tools/spritesheet.py frames data/animations/specs/hero_frames.json                       # sheet + spec -> SpriteFrames .tres
  python tools/spritesheet.py example                                                              # print an example spec

Spec (frames):
{ "texture": "assets/images-placeholder/characters/hero_sheet.svg",
  "frame_size": [16, 16]  |  "grid": [cols, rows],     "margin": [0, 0], "separation": [0, 0],
  "animations": {
     "idle_down": {"frames": [0], "fps": 1, "loop": true},
     "walk_down": {"row": 1, "start": 0, "count": 4, "fps": 8, "loop": true},
     "attack":    {"frames": [8, 9, {"index": 10, "duration": 2}], "fps": 12, "loop": false} } }
Frame index = row * cols + col (left->right, top->bottom). Animation names: [a-z0-9_]+ ; suggested "<state>_<direction>".
"""
from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from _common import ROOT, norm, setup_stdout

COLORS = {"player": "#4C99FF", "enemy": "#E64D4D", "neutral": "#B3B3B3", "collectible": "#FFD933", "obstacle": "#8C6640"}
SVG_NS = "http://www.w3.org/2000/svg"
EXAMPLE = {
    "texture": "assets/images-placeholder/characters/hero_sheet.svg", "frame_size": [16, 16],
    "animations": {"idle_down": {"frames": [0], "fps": 1, "loop": True},
                   "walk_down": {"row": 1, "start": 0, "count": 4, "fps": 8, "loop": True}}}


# ------------------------------------------------------------------ image size
def image_size(path: Path):
    data = path.read_bytes()
    if data[:8] == b"\x89PNG\r\n\x1a\n":
        w, h = struct.unpack(">II", data[16:24])
        return int(w), int(h)
    if path.suffix.lower() == ".svg":
        root = ET.fromstring(data.decode("utf-8", errors="replace"))
        def num(v):
            m = re.match(r"^\s*([\d.]+)", v or "")
            return float(m.group(1)) if m else None
        w, h = num(root.get("width")), num(root.get("height"))
        if (w is None or h is None) and root.get("viewBox"):
            vb = [float(x) for x in re.split(r"[ ,]+", root.get("viewBox").strip())]
            w, h = vb[2], vb[3]
        if w is None or h is None:
            raise ValueError("SVG needs width/height or viewBox")
        return int(round(w)), int(round(h))
    raise ValueError(f"unsupported image type '{path.suffix}' (PNG and SVG are supported)")


def parse_pair(text: str, what: str):
    m = re.match(r"^(\d+)x(\d+)$", text)
    if not m:
        raise SystemExit(f"ERROR: {what} must look like 16x16")
    return int(m.group(1)), int(m.group(2))


# ------------------------------------------------------------------ grid math
class Grid:
    def __init__(self, size, spec):
        w, h = size
        mx, my = spec.get("margin", [0, 0])
        sx, sy = spec.get("separation", [0, 0])
        if "grid" in spec:
            self.cols, self.rows = spec["grid"]
            fw = (w - 2 * mx - (self.cols - 1) * sx) / self.cols
            fh = (h - 2 * my - (self.rows - 1) * sy) / self.rows
            if fw != int(fw) or fh != int(fh) or fw <= 0 or fh <= 0:
                raise ValueError(f"sheet {w}x{h} does not divide into a {self.cols}x{self.rows} grid (frame would be {fw}x{fh})")
            self.fw, self.fh = int(fw), int(fh)
        else:
            self.fw, self.fh = spec["frame_size"]
            self.cols = (w - 2 * mx + sx) // (self.fw + sx)
            self.rows = (h - 2 * my + sy) // (self.fh + sy)
            if self.cols < 1 or self.rows < 1:
                raise ValueError(f"frame {self.fw}x{self.fh} does not fit in sheet {w}x{h}")
        self.mx, self.my, self.sx, self.sy = mx, my, sx, sy
        self.count = self.cols * self.rows

    def rect(self, index: int):
        col, row = index % self.cols, index // self.cols
        return (self.mx + col * (self.fw + self.sx), self.my + row * (self.fh + self.sy), self.fw, self.fh)


def expand_frames(name: str, anim: dict, grid: Grid, errors: list) -> list:
    """-> list of (index, duration)"""
    out = []
    if "frames" in anim:
        for f in anim["frames"]:
            out.append((int(f["index"]), float(f.get("duration", 1.0))) if isinstance(f, dict) else (int(f), 1.0))
    elif "row" in anim:
        start, count = int(anim.get("start", 0)), int(anim.get("count", grid.cols))
        out = [(int(anim["row"]) * grid.cols + start + i, 1.0) for i in range(count)]
    else:
        errors.append(f"{name}: needs 'frames' or 'row'")
    for idx, _ in out:
        if not 0 <= idx < grid.count:
            errors.append(f"{name}: frame index {idx} is outside the sheet (0..{grid.count - 1})")
    if not out:
        errors.append(f"{name}: no frames")
    return out


# ------------------------------------------------------------------ commands
def cmd_example(_):
    print(json.dumps(EXAMPLE, indent=2))
    return 0


def cmd_inspect(a):
    path = ROOT / norm(a.image)
    w, h = image_size(path)
    print(f"{norm(a.image)}: {w}x{h}")
    if a.frame:
        fw, fh = parse_pair(a.frame, "--frame")
        print(f"frame {fw}x{fh}: {w // fw} cols x {h // fh} rows = {(w // fw) * (h // fh)} frames" + ("" if (w % fw == 0 and h % fh == 0) else "  (WARNING: size is not a multiple of the frame)"))
    else:
        for s in (8, 16, 24, 32, 48, 64, 96, 128):
            if w % s == 0 and h % s == 0 and w >= s and h >= s:
                print(f"  frame {s}x{s}: {w // s} cols x {h // s} rows = {(w // s) * (h // s)} frames")
    return 0


def sheet_svg(cols, rows, fw, fh, role, row_names):
    fill = COLORS[role]
    parts = [f'<svg xmlns="{SVG_NS}" width="{cols * fw}" height="{rows * fh}" viewBox="0 0 {cols * fw} {rows * fh}">']
    fs = max(5, min(fw, fh) // 3)
    for r in range(rows):
        for c in range(cols):
            idx = r * cols + c
            shade = 0.55 + 0.45 * ((c % 2) * 0.5 + 0.5)
            hx = fill.lstrip("#")
            rgb = [int(int(hx[i:i + 2], 16) * shade) for i in (0, 2, 4)]
            parts.append(f'<rect x="{c * fw + 1}" y="{r * fh + 1}" width="{fw - 2}" height="{fh - 2}" fill="#{rgb[0]:02X}{rgb[1]:02X}{rgb[2]:02X}" stroke="#202020" stroke-width="1"/>')
            parts.append(f'<text x="{c * fw + fw / 2:g}" y="{r * fh + fh / 2 + fs / 3:g}" font-family="sans-serif" font-size="{fs}" text-anchor="middle" fill="#FFFFFF">{idx}</text>')
    parts.append("</svg>")
    return "\n".join(parts) + "\n"


def add_manifest(rel_file: str, used_by: str, size: str, frames: int):
    manifest = ROOT / "assets" / "images-placeholder" / "MANIFEST.md"
    if not manifest.exists():
        manifest.parent.mkdir(parents=True, exist_ok=True)
        manifest.write_text("# Placeholder manifest\n\n| File | Used by (scene/resource + property) | Size | Pivot | Frames | Status | Final path |\n|---|---|---|---|---|---|---|\n", encoding="utf-8")
    with manifest.open("a", encoding="utf-8", newline="\n") as f:
        f.write(f"| {rel_file} | {used_by} | {size} | center | {frames} | placeholder | - |\n")


def cmd_placeholder(a):
    fw, fh = parse_pair(a.frame, "--frame")
    names = [n.strip() for n in a.rows.split(",") if n.strip()] if a.rows else []
    for n in names:
        if not re.match(r"^[a-z0-9_]+$", n):
            raise SystemExit(f"ERROR: bad animation name '{n}'")
    rows = len(names) or a.nrows
    rel = a.name.strip("/").replace("\\", "/")
    out = ROOT / "assets" / "images-placeholder" / f"{rel}_sheet.svg"
    spec_path = ROOT / "data" / "animations" / "specs" / f"{Path(rel).name}_frames.json"
    if (out.exists() or spec_path.exists()) and not a.force:
        print(f"ERROR: {out.relative_to(ROOT).as_posix()} or the spec exists (use --force)")
        return 1
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(sheet_svg(a.cols, rows, fw, fh, a.role, names), encoding="utf-8", newline="\n")
    anims = {}
    for r, n in enumerate(names):
        anims[n] = {"row": r, "start": 0, "count": a.cols, "fps": a.fps, "loop": not n.startswith(("attack", "hit", "death"))}
    if not anims:
        anims["default"] = {"row": 0, "start": 0, "count": a.cols, "fps": a.fps, "loop": True}
    spec = {"texture": out.relative_to(ROOT).as_posix(), "frame_size": [fw, fh], "animations": anims}
    spec_path.parent.mkdir(parents=True, exist_ok=True)
    spec_path.write_text(json.dumps(spec, indent=2) + "\n", encoding="utf-8")
    add_manifest(f"{rel}_sheet.svg", f"data/animations/{Path(rel).name}_frames.tres", f"{a.cols * fw}x{rows * fh}", a.cols * rows)
    print(f"created {out.relative_to(ROOT).as_posix()} ({a.cols}x{rows} frames of {fw}x{fh})")
    print(f"created {spec_path.relative_to(ROOT).as_posix()}  -> next: python tools/spritesheet.py frames {spec_path.relative_to(ROOT).as_posix()}")
    return 0


def cmd_pack(a):
    fw, fh = parse_pair(a.frame, "--frame")
    files = [ROOT / norm(f) for f in a.frames_files]
    for f in files:
        if not f.exists():
            print(f"ERROR: {f.name} not found")
            return 1
    cols = a.cols or len(files)
    rows = (len(files) + cols - 1) // cols
    rel = a.name.strip("/").replace("\\", "/")
    if all(f.suffix.lower() == ".svg" for f in files):
        ET.register_namespace("", SVG_NS)
        out = ROOT / "assets" / "images-placeholder" / f"{rel}_sheet.svg"
        root = ET.Element(f"{{{SVG_NS}}}svg", {"width": str(cols * fw), "height": str(rows * fh), "viewBox": f"0 0 {cols * fw} {rows * fh}"})
        for i, f in enumerate(files):
            src = ET.fromstring(f.read_text(encoding="utf-8"))
            w, h = image_size(f)
            nested = ET.SubElement(root, f"{{{SVG_NS}}}svg", {"x": str((i % cols) * fw), "y": str((i // cols) * fh), "width": str(fw), "height": str(fh),
                                                              "viewBox": src.get("viewBox") or f"0 0 {w} {h}"})
            for child in list(src):
                nested.append(child)
        out.parent.mkdir(parents=True, exist_ok=True)
        ET.ElementTree(root).write(out, encoding="utf-8", xml_declaration=False)
        add_manifest(f"{rel}_sheet.svg", "packed from " + ", ".join(f.name for f in files)[:60], f"{cols * fw}x{rows * fh}", len(files))
        print(f"packed {len(files)} SVG frames -> {out.relative_to(ROOT).as_posix()} ({cols}x{rows} of {fw}x{fh})")
        return 0
    try:
        from PIL import Image  # type: ignore
    except ImportError:
        print("ERROR: packing PNG frames needs Pillow (pip install pillow)")
        return 2
    sheet = Image.new("RGBA", (cols * fw, rows * fh), (0, 0, 0, 0))
    for i, f in enumerate(files):
        img = Image.open(f).convert("RGBA")
        if img.size != (fw, fh):
            print(f"ERROR: {f.name} is {img.size[0]}x{img.size[1]}, expected {fw}x{fh}")
            return 1
        sheet.paste(img, ((i % cols) * fw, (i // cols) * fh))
    out = ROOT / "assets" / "images" / f"{rel}_sheet.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out)
    print(f"packed {len(files)} PNG frames -> {out.relative_to(ROOT).as_posix()}")
    return 0


def cmd_frames(a):
    spec_path = ROOT / norm(a.spec)
    spec = json.loads(spec_path.read_text(encoding="utf-8"))
    tex = norm(spec["texture"])
    errors: list = []
    try:
        grid = Grid(image_size(ROOT / tex), spec)
    except (ValueError, OSError, ET.ParseError, KeyError) as exc:
        print(f"ERROR {exc}")
        return 1
    regions: dict = {}
    anim_defs = []
    for name, anim in spec.get("animations", {}).items():
        if not re.match(r"^[a-z0-9_]+$", name):
            errors.append(f"bad animation name '{name}' (use [a-z0-9_])")
        fps = float(anim.get("fps", 8))
        if fps <= 0:
            errors.append(f"{name}: fps must be > 0")
        frames = expand_frames(name, anim, grid, errors)
        for idx, _ in frames:
            regions.setdefault(idx, f"AtlasTexture_f{idx}")
        anim_defs.append((name, fps, bool(anim.get("loop", True)), frames))
    if errors:
        for e in errors:
            print("ERROR " + e)
        return 1
    lines = [f'[gd_resource type="SpriteFrames" load_steps={len(regions) + 2} format=3]', "",
             f'[ext_resource type="Texture2D" path="res://{tex}" id="1_sheet"]', ""]
    for idx in sorted(regions):
        x, y, w, h = grid.rect(idx)
        lines += [f'[sub_resource type="AtlasTexture" id="{regions[idx]}"]', 'atlas = ExtResource("1_sheet")', f"region = Rect2({x}, {y}, {w}, {h})", ""]
    blocks = []
    for name, fps, loop, frames in anim_defs:
        fr = ",\n".join('{\n"duration": %s,\n"texture": SubResource("%s")\n}' % (repr(float(d)), regions[i]) for i, d in frames)
        blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % (fr, "true" if loop else "false", name, repr(float(fps))))
    lines += ["[resource]", "animations = [" + ", ".join(blocks) + "]"]
    out = (ROOT / (norm(a.out) if a.out else f"data/animations/{spec_path.stem}.tres")).resolve()
    if ROOT.resolve() not in out.parents:
        print("ERROR: --out must be inside the project")
        return 1
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"wrote {out.relative_to(ROOT.resolve()).as_posix()}: {len(anim_defs)} animations, {len(regions)} frames used of {grid.count} ({grid.cols}x{grid.rows} grid, frame {grid.fw}x{grid.fh})")
    for name, fps, loop, frames in anim_defs:
        print(f"  {name}: {len(frames)} frames @ {fps:g} fps{' loop' if loop else ''}")
    return 0


def main() -> int:
    setup_stdout()
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("example")
    p = sub.add_parser("inspect"); p.add_argument("image"); p.add_argument("--frame", default="")
    p = sub.add_parser("placeholder"); p.add_argument("name"); p.add_argument("--frame", default="16x16"); p.add_argument("--cols", type=int, default=4)
    p.add_argument("--rows", default="", help="comma list of animation names, one per row"); p.add_argument("--nrows", type=int, default=1)
    p.add_argument("--role", choices=sorted(COLORS), default="neutral"); p.add_argument("--fps", type=float, default=8); p.add_argument("--force", action="store_true")
    p = sub.add_parser("pack"); p.add_argument("name"); p.add_argument("frames_files", nargs="+"); p.add_argument("--frame", required=True); p.add_argument("--cols", type=int, default=0)
    p = sub.add_parser("frames"); p.add_argument("spec"); p.add_argument("--out", default="")
    a = ap.parse_args()
    return {"example": cmd_example, "inspect": cmd_inspect, "placeholder": cmd_placeholder, "pack": cmd_pack, "frames": cmd_frames}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
