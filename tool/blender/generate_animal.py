"""
generate_animal.py — Blender Python script to create stylized low-poly animals.

Usage:
    blender --background --python generate_animal.py -- --animal lion
    blender --background --python generate_animal.py -- --animal penguin
    blender --background --python generate_animal.py -- --all

This script creates a parameterized base animal mesh with:
- A rounded body (squished/stretched sphere)
- A round head (sphere)
- Simple limbs (cylinders)
- Continent-appropriate coloring

Art direction: Cute, chibi-style, recognizable silhouette, child-friendly.
Target: < 800 triangles per animal for mobile performance.

Output: <animal_name>.glb and <animal_name>.blend
"""

import bpy
import sys
import os
import math

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))
EXPORT_DIR = os.path.join(os.path.dirname(OUTPUT_DIR), "..", "assets", "models", "animals")

# --- Animal Definitions ---
# Each animal has parameters controlling the procedural mesh generation.
# For production, these would be manually refined in Blender after generation.

ANIMALS = {
    "lion": {
        "body_scale": (1.0, 0.7, 0.6),
        "head_scale": (0.55, 0.5, 0.5),
        "head_offset": (0.8, 0, 0.3),
        "body_color": (0.85, 0.65, 0.3, 1.0),
        "head_color": (0.9, 0.7, 0.35, 1.0),
        "leg_count": 4,
        "leg_length": 0.4,
        "has_tail": True,
        "tail_length": 0.7,
        "ear_size": 0.15,
        "continent": "africa",
    },
    "penguin": {
        "body_scale": (0.4, 0.35, 0.7),
        "head_scale": (0.3, 0.28, 0.3),
        "head_offset": (0, 0, 0.8),
        "body_color": (0.1, 0.1, 0.12, 1.0),
        "head_color": (0.1, 0.1, 0.12, 1.0),
        "leg_count": 2,
        "leg_length": 0.2,
        "has_tail": False,
        "tail_length": 0,
        "ear_size": 0,
        "continent": "antarctica",
    },
    "tiger": {
        "body_scale": (1.1, 0.6, 0.55),
        "head_scale": (0.5, 0.48, 0.48),
        "head_offset": (0.85, 0, 0.25),
        "body_color": (0.9, 0.5, 0.1, 1.0),
        "head_color": (0.92, 0.55, 0.15, 1.0),
        "leg_count": 4,
        "leg_length": 0.45,
        "has_tail": True,
        "tail_length": 0.8,
        "ear_size": 0.12,
        "continent": "asia",
    },
    "fox": {
        "body_scale": (0.7, 0.4, 0.4),
        "head_scale": (0.38, 0.32, 0.35),
        "head_offset": (0.65, 0, 0.2),
        "body_color": (0.85, 0.35, 0.1, 1.0),
        "head_color": (0.9, 0.4, 0.12, 1.0),
        "leg_count": 4,
        "leg_length": 0.3,
        "has_tail": True,
        "tail_length": 0.6,
        "ear_size": 0.18,
        "continent": "europe",
    },
    "kangaroo": {
        "body_scale": (0.7, 0.5, 0.9),
        "head_scale": (0.35, 0.3, 0.35),
        "head_offset": (0.2, 0, 1.0),
        "body_color": (0.65, 0.45, 0.3, 1.0),
        "head_color": (0.7, 0.5, 0.35, 1.0),
        "leg_count": 2,
        "leg_length": 0.5,
        "has_tail": True,
        "tail_length": 0.9,
        "ear_size": 0.2,
        "continent": "australia",
    },
    "bison": {
        "body_scale": (1.2, 0.8, 0.8),
        "head_scale": (0.55, 0.5, 0.5),
        "head_offset": (0.9, 0, 0.15),
        "body_color": (0.35, 0.22, 0.12, 1.0),
        "head_color": (0.3, 0.18, 0.1, 1.0),
        "leg_count": 4,
        "leg_length": 0.5,
        "has_tail": True,
        "tail_length": 0.4,
        "ear_size": 0.1,
        "continent": "north_america",
    },
    "llama": {
        "body_scale": (0.8, 0.5, 0.6),
        "head_scale": (0.3, 0.25, 0.35),
        "head_offset": (0.3, 0, 1.0),
        "body_color": (0.92, 0.88, 0.8, 1.0),
        "head_color": (0.95, 0.9, 0.82, 1.0),
        "leg_count": 4,
        "leg_length": 0.6,
        "has_tail": True,
        "tail_length": 0.25,
        "ear_size": 0.18,
        "continent": "south_america",
    },
}


def clear_scene():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)


def make_material(name, color):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = 0.75
    return mat


def create_animal(name, params):
    """Generate a simple stylized animal from parameters."""
    print(f"Generating: {name}")
    clear_scene()

    body_mat = make_material(f"{name}_body", params["body_color"])
    head_mat = make_material(f"{name}_head", params["head_color"])

    # --- Body ---
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=1, location=(0, 0, 0))
    body = bpy.context.active_object
    body.name = f"{name}_body"
    body.scale = params["body_scale"]
    bpy.ops.object.shade_smooth()
    body.data.materials.append(body_mat)

    # --- Head ---
    hx, hy, hz = params["head_offset"]
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=1, location=(hx, hy, hz))
    head = bpy.context.active_object
    head.name = f"{name}_head"
    head.scale = params["head_scale"]
    bpy.ops.object.shade_smooth()
    head.data.materials.append(head_mat)

    # --- Ears ---
    ear_size = params.get("ear_size", 0)
    if ear_size > 0:
        for side in [-1, 1]:
            bpy.ops.mesh.primitive_uv_sphere_add(
                segments=8, ring_count=6, radius=ear_size,
                location=(hx, hy + side * params["head_scale"][1] * 0.8, hz + params["head_scale"][2] * 0.7)
            )
            ear = bpy.context.active_object
            ear.name = f"{name}_ear_{'L' if side < 0 else 'R'}"
            bpy.ops.object.shade_smooth()
            ear.data.materials.append(head_mat)

    # --- Legs ---
    leg_count = params["leg_count"]
    leg_length = params["leg_length"]
    bx, by, bz = params["body_scale"]

    if leg_count == 4:
        leg_positions = [
            (bx * 0.5, -by * 0.6, -bz),
            (bx * 0.5, by * 0.6, -bz),
            (-bx * 0.5, -by * 0.6, -bz),
            (-bx * 0.5, by * 0.6, -bz),
        ]
    elif leg_count == 2:
        leg_positions = [
            (0, -by * 0.4, -bz),
            (0, by * 0.4, -bz),
        ]
    else:
        leg_positions = []

    for i, (lx, ly, lz) in enumerate(leg_positions):
        bpy.ops.mesh.primitive_cylinder_add(
            vertices=8, radius=0.08, depth=leg_length,
            location=(lx, ly, lz - leg_length / 2)
        )
        leg = bpy.context.active_object
        leg.name = f"{name}_leg_{i}"
        bpy.ops.object.shade_smooth()
        leg.data.materials.append(body_mat)

    # --- Tail ---
    if params.get("has_tail"):
        tail_len = params["tail_length"]
        bpy.ops.mesh.primitive_cylinder_add(
            vertices=6, radius=0.05, depth=tail_len,
            location=(-bx - tail_len / 2 * 0.7, 0, 0)
        )
        tail = bpy.context.active_object
        tail.name = f"{name}_tail"
        tail.rotation_euler = (0, math.radians(30), 0)
        bpy.ops.object.shade_smooth()
        tail.data.materials.append(body_mat)

    # --- Eyes (simple small spheres) ---
    eye_mat = make_material(f"{name}_eye", (0.05, 0.05, 0.05, 1.0))
    hs = params["head_scale"]
    for side in [-1, 1]:
        bpy.ops.mesh.primitive_uv_sphere_add(
            segments=8, ring_count=6, radius=0.05,
            location=(hx + hs[0] * 0.7, hy + side * hs[1] * 0.5, hz + hs[2] * 0.2)
        )
        eye = bpy.context.active_object
        eye.name = f"{name}_eye_{'L' if side < 0 else 'R'}"
        eye.data.materials.append(eye_mat)

    # --- Select all and join into single mesh ---
    bpy.ops.object.select_all(action='SELECT')
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    body.name = name

    return body


def export_animal(name):
    """Export current scene as .glb"""
    os.makedirs(EXPORT_DIR, exist_ok=True)

    glb_path = os.path.join(EXPORT_DIR, f"{name}.glb")
    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format='GLB',
        use_selection=False,
        export_apply=True,
    )
    print(f"  Exported: {glb_path}")

    blend_path = os.path.join(OUTPUT_DIR, f"{name}.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    print(f"  Saved:    {blend_path}")


def parse_args():
    """Parse arguments after '--' separator."""
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1:]
    else:
        argv = []

    animal_name = None
    gen_all = False

    i = 0
    while i < len(argv):
        if argv[i] == "--animal" and i + 1 < len(argv):
            animal_name = argv[i + 1]
            i += 2
        elif argv[i] == "--all":
            gen_all = True
            i += 1
        else:
            i += 1

    return animal_name, gen_all


def main():
    animal_name, gen_all = parse_args()

    if gen_all:
        print(f"=== Generating all {len(ANIMALS)} animals ===")
        for name, params in ANIMALS.items():
            create_animal(name, params)
            export_animal(name)
        print("=== All animals generated ===")
    elif animal_name:
        if animal_name not in ANIMALS:
            print(f"Unknown animal: {animal_name}")
            print(f"Available: {', '.join(ANIMALS.keys())}")
            sys.exit(1)
        create_animal(animal_name, ANIMALS[animal_name])
        export_animal(animal_name)
    else:
        print("Usage:")
        print("  blender --background --python generate_animal.py -- --animal <name>")
        print("  blender --background --python generate_animal.py -- --all")
        print(f"\nAvailable animals: {', '.join(ANIMALS.keys())}")


if __name__ == "__main__":
    main()
