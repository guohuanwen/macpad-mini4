#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Regenerate dimensions.scad from design.json and export printable STL files."""
import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

CAD_DIR = Path(__file__).resolve().parent
STL_DIR = CAD_DIR.parent / "stl"


def generate_dimensions() -> None:
    d = json.loads((CAD_DIR / "design.json").read_text(encoding="utf-8"))
    c, e, m, u = (d[k] for k in ("case", "encoder", "controller", "usb"))
    b = d["battery"]
    values = dict(
        W=c["width"],
        D=c["depth"],
        H=c["height"],
        wall=c["wall"],
        floor_z=c["floor"],
        plate=c["plate"],
        R=c["corner"],
        seam=c["seam"],
        keys=[[k["x"], k["y"]] for k in d["keys"]],
        switch_hole=d["switch_hole"],
        enc=[e["x"], e["y"]],
        encoder_hole=e["hole"],
        knob_d=e["knob_diameter"],
        encoder_spacer_h=e["spacer"],
        knob_bottom=e["knob_bottom"],
        module_x=m["x"],
        module_y=m["y"],
        module_shelf=m["shelf_top"],
        usb_x=u["x"],
        usb_z=u["z"],
        usb_w=u["width"],
        usb_h=u["height"],
        switch_x=d["battery_switch"]["x"],
        switch_y=d["battery_switch"]["y"],
        usb_r=u["radius"],
        usb_chamfer=u["entry_chamfer"],
        seam_gap=c["seam_gap"],
        edge_r=c["edge_radius"],
        knob_h=e["knob_height"],
        socket_depth=e["socket_depth"],
        keycap_z=d["keycap_z"],
        nut_clear_d=e["nut_clearance_diameter"],
        nut_clear_h=e["nut_clearance_depth"],
        mounts=d["mounts"],
        controller_screws=m["retainer_screws"],
        switch_screws=d["battery_switch"]["retainer_screws"],
        batt_x=b["x"],
        batt_y=b["y"],
        batt_w=b["width"],
        batt_d=b["depth"],
        batt_h=b["height"],
        batt_z=b["z"],
        pet_w=b["insulation_width"],
        pet_d=b["insulation_depth"],
        pet_z=b["insulation_z"],
        pet_h=b["insulation_thickness"],
        pet_post_d=b["support_diameter"],
        pet_r=b["insulation_corner"],
    )
    for kind, prefix in [("controller", "ctrl"), ("switch", "sw")]:
        for k, v in d["retention"][kind].items():
            if isinstance(v, (int, float, list)):
                values[prefix + "_" + k] = v
    values.update(
        base_chamfer=c["bottom_chamfer"],
        feet_drop=d["base_print"]["feet_protrusion"],
    )
    (CAD_DIR / "dimensions.scad").write_text(
        "// Generated from design.json by export_stl.py\n"
        + "".join(f"{k}={json.dumps(v)};\n" for k, v in values.items()),
        encoding="utf-8",
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Export MacPad Mini4 printable STLs via OpenSCAD.")
    parser.add_argument(
        "--openscad",
        default=os.environ.get(
            "OPENSCAD_BIN",
            shutil.which("openscad") or "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD",
        ),
        help="Path to OpenSCAD executable (Manifold backend required).",
    )
    parser.add_argument(
        "--dimensions-only",
        action="store_true",
        help="Only regenerate dimensions.scad from design.json.",
    )
    args = parser.parse_args()

    generate_dimensions()
    if args.dimensions_only:
        print("Regenerated dimensions.scad")
        return

    parts_dir = STL_DIR / "parts"
    coupons_dir = STL_DIR / "fit-coupons"
    parts_dir.mkdir(parents=True, exist_ok=True)
    coupons_dir.mkdir(parents=True, exist_ok=True)

    scad = str(CAD_DIR / "Mini4.scad")
    for name in ["base", "top", "knob", "controller-retainer", "switch-retainer"]:
        out = str(parts_dir / f"Mini4-{name}.stl")
        subprocess.run(
            [args.openscad, "--backend=Manifold", "--hardwarnings", "--export-format", "binstl", "-D", f'part="{name}"', "-o", out, scad],
            check=True,
        )
        print(f"Exported parts/Mini4-{name}.stl", flush=True)

    for name in ["coupon", "shaft-coupon", "controller-fit", "switch-fit"]:
        out = str(coupons_dir / f"Mini4-{name}.stl")
        subprocess.run(
            [args.openscad, "--backend=Manifold", "--hardwarnings", "--export-format", "binstl", "-D", f'part="{name}"', "-o", out, scad],
            check=True,
        )
        print(f"Exported fit-coupons/Mini4-{name}.stl", flush=True)


if __name__ == "__main__":
    main()
