#!/usr/bin/env python3
"""Generate deterministic cylindrical UV coordinates for original opponent OBJ meshes.

The original source geometry and MTL material groups remain unchanged. This
utility adds a reproducible UV layer so future texture atlases can be authored
without replacing the existing multi-material palette.
"""
from __future__ import annotations

import argparse
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECTIONS = {
    "dealer": "y",
    "shark": "z",
    "reaper": "y",
}


def uv_for(point: tuple[float, float, float], bounds: list[tuple[float, float]], axis: str) -> tuple[float, float]:
    x, y, z = point
    (min_x, max_x), (min_y, max_y), (min_z, max_z) = bounds
    if axis == "z":
        center_x = (min_x + max_x) * 0.5
        center_y = (min_y + max_y) * 0.5
        u = math.atan2(y - center_y, x - center_x) / (2.0 * math.pi) + 0.5
        v = (z - min_z) / max(max_z - min_z, 1e-9)
    else:
        center_x = (min_x + max_x) * 0.5
        center_z = (min_z + max_z) * 0.5
        u = math.atan2(z - center_z, x - center_x) / (2.0 * math.pi) + 0.5
        v = (y - min_y) / max(max_y - min_y, 1e-9)
    return u, v


def process(path: Path, axis: str, write: bool) -> None:
    lines = path.read_text(encoding="utf-8").splitlines()
    if any(line.startswith("vt ") for line in lines):
        if not write:
            validate(lines, path)
            return
        # Strip only generated texture-coordinate references, then rebuild
        # them from the current vertex positions. This makes --write repeatable.
        rebuilt: list[str] = []
        for line in lines:
            if line.startswith("vt "):
                continue
            if line.startswith("f "):
                vertex_tokens = [token.split("/")[0] for token in line.split()[1:]]
                line = "f " + " ".join(vertex_tokens)
            rebuilt.append(line)
        lines = rebuilt

    vertices: list[tuple[float, float, float]] = []
    face_rows: list[tuple[int, list[str]]] = []
    groups: set[str] = set()
    materials: set[str] = set()
    for line_index, line in enumerate(lines):
        if line.startswith("v "):
            values = tuple(float(value) for value in line.split()[1:4])
            if len(values) != 3:
                raise ValueError(f"{path}:{line_index + 1}: malformed vertex")
            vertices.append(values)
        elif line.startswith("g "):
            groups.add(line[2:].strip())
        elif line.startswith("usemtl "):
            materials.add(line[7:].strip())
        elif line.startswith("f "):
            face_rows.append((line_index, line.split()[1:]))

    if len(vertices) < 24 or len(face_rows) < 24 or len(groups) < 3 or len(materials) < 3:
        raise ValueError(f"{path}: incomplete model geometry/material groups")
    bounds = [(min(v[i] for v in vertices), max(v[i] for v in vertices)) for i in range(3)]
    if any(high - low <= 0.01 for low, high in bounds):
        raise ValueError(f"{path}: degenerate model bounds")

    face_uv_lines: dict[int, str] = {}
    uv_lines: list[str] = []
    for line_index, tokens in face_rows:
        indices: list[int] = []
        uvs: list[tuple[float, float]] = []
        for token in tokens:
            if "/" in token:
                raise ValueError(f"{path}: unexpected existing face attributes in {token}")
            vertex_index = int(token)
            if vertex_index < 0:
                vertex_index = len(vertices) + vertex_index + 1
            if not 1 <= vertex_index <= len(vertices):
                raise ValueError(f"{path}: face vertex index out of range")
            indices.append(vertex_index)
            uvs.append(uv_for(vertices[vertex_index - 1], bounds, axis))
        us = [uv[0] for uv in uvs]
        if max(us) - min(us) > 0.5:
            uvs = [(u + 1.0 if u < 0.5 else u, v) for u, v in uvs]
        rewritten: list[str] = []
        for vertex_index, (u, v) in zip(indices, uvs):
            uv_lines.append(f"vt {u:.6f} {v:.6f}")
            rewritten.append(f"{vertex_index}/{len(uv_lines)}")
        face_uv_lines[line_index] = "f " + " ".join(rewritten)

    if write:
        first_face = min(index for index, _ in face_rows)
        output = lines[:first_face] + uv_lines + lines[first_face:]
        for line_index, rewritten in face_uv_lines.items():
            output[line_index + len(uv_lines)] = rewritten
        path.write_text("\n".join(output) + "\n", encoding="utf-8")
        lines = output
    validate(lines, path)


def validate(lines: list[str], path: Path) -> None:
    vertex_count = sum(line.startswith("v ") for line in lines)
    uv_count = sum(line.startswith("vt ") for line in lines)
    faces = [line.split()[1:] for line in lines if line.startswith("f ")]
    groups = [line for line in lines if line.startswith("g ")]
    materials = [line for line in lines if line.startswith("usemtl ")]
    if len(groups) < 3 or len(set(materials)) < 3 or len(faces) < 24:
        raise ValueError(f"{path}: expected multiple named mesh/material groups")
    if uv_count < sum(len(face) for face in faces):
        raise ValueError(f"{path}: UV coverage is incomplete")
    for face in faces:
        for token in face:
            parts = token.split("/")
            if len(parts) != 2 or not parts[0] or not parts[1]:
                raise ValueError(f"{path}: face is missing a vertex/UV reference")
            vertex_index, uv_index = int(parts[0]), int(parts[1])
            if not 1 <= vertex_index <= vertex_count or not 1 <= uv_index <= uv_count:
                raise ValueError(f"{path}: invalid face vertex/UV index")
    print(f"PASS {path.relative_to(ROOT)}: {vertex_count} vertices, {len(faces)} faces, {uv_count} UV corners, {len(groups)} mesh groups, {len(set(materials))} materials")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true", help="add UV coordinates to source OBJ files")
    args = parser.parse_args()
    for name, axis in PROJECTIONS.items():
        process(ROOT / "assets" / "models" / "opponents" / f"{name}.obj", axis, args.write)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
