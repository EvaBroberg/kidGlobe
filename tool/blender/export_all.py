"""
export_all.py — Batch export all .blend files to .glb for Flutter.

Usage:
    blender --background --python export_all.py

Scans the tool/blender/ directory for .blend files and exports each as .glb
to the appropriate assets directory.
"""

import bpy
import os
import glob

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", ".."))
GLOBE_EXPORT_DIR = os.path.join(PROJECT_ROOT, "assets", "models", "globe")
ANIMAL_EXPORT_DIR = os.path.join(PROJECT_ROOT, "assets", "models", "animals")


def export_blend_to_glb(blend_path, output_dir):
    """Open a .blend file and export it as .glb."""
    filename = os.path.splitext(os.path.basename(blend_path))[0]
    glb_path = os.path.join(output_dir, f"{filename}.glb")

    os.makedirs(output_dir, exist_ok=True)

    # Open the blend file
    bpy.ops.wm.open_mainfile(filepath=blend_path)

    # Export
    bpy.ops.export_scene.gltf(
        filepath=glb_path,
        export_format='GLB',
        use_selection=False,
        export_apply=True,
    )
    print(f"  {filename}.blend -> {glb_path}")


def main():
    blend_files = glob.glob(os.path.join(SCRIPT_DIR, "*.blend"))

    if not blend_files:
        print("No .blend files found in tool/blender/")
        print("Run generate_globe.py and generate_animal.py first.")
        return

    print(f"=== Exporting {len(blend_files)} .blend files ===")

    for blend_path in sorted(blend_files):
        filename = os.path.basename(blend_path)

        if filename == "globe.blend":
            export_blend_to_glb(blend_path, GLOBE_EXPORT_DIR)
        else:
            export_blend_to_glb(blend_path, ANIMAL_EXPORT_DIR)

    print("=== Export complete ===")


if __name__ == "__main__":
    main()
