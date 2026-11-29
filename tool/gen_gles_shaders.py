#!/usr/bin/env python3
"""Converts the Flutter runtime-effect shaders in shaders/ to OpenGL ES 3.0 shaders
for the Android live wallpaper (android/app/src/main/assets/wallpaper/).

Run after editing any shader:  python3 tool/gen_gles_shaders.py
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "shaders"
OUT = ROOT / "android/app/src/main/assets/wallpaper"

HEADER = "#version 300 es\nprecision highp float;\nprecision highp int;\n"


def convert(text: str) -> str:
    text = text.replace("#version 460 core\n", "")
    text = text.replace("#include <flutter/runtime_effect.glsl>\n", "")
    # Flutter's fragment coordinates have the origin at the top-left; GL's at the bottom-left.
    text = text.replace("FlutterFragCoord().xy", "vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y)")
    if "FlutterFragCoord" in text:
        raise SystemExit("unhandled FlutterFragCoord usage")
    return HEADER + text.lstrip()


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for f in sorted(SRC.glob("*.frag")):
        (OUT / f.name).write_text(convert(f.read_text()))
        print("wrote", (OUT / f.name).relative_to(ROOT))


if __name__ == "__main__":
    main()
