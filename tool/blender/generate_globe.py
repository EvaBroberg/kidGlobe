"""
generate_globe.py — Blender Python script to create a stylized kidGlobe Earth.

Usage:
    blender --background --python generate_globe.py

Output:
    globe.blend  — Blender file with the globe mesh
    globe.glb    — Exported glTF binary for Flutter

Art direction: Low-poly stylized globe with distinct colored continent regions,
suitable for a children's educational app on mobile devices.
"""

import bpy
import bmesh
import math
import os

# --- Configuration ---

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))
GLOBE_SUBDIVISIONS = 32  # Enough detail for smooth sphere, mobile-friendly
GLOBE_RADIUS = 1.0

OCEAN_COLOR = (0.29, 0.56, 0.85, 1.0)  # Soft blue

# Continent colors matching app theme (AppTheme.continentColors)
CONTINENT_COLORS = {
    "africa":        (0.91, 0.57, 0.35, 1.0),
    "antarctica":    (0.83, 0.90, 0.95, 1.0),
    "asia":          (0.96, 0.78, 0.26, 1.0),
    "europe":        (0.50, 0.70, 0.85, 1.0),
    "north_america": (0.36, 0.68, 0.37, 1.0),
    "south_america": (0.51, 0.76, 0.25, 1.0),
    "australia":     (0.91, 0.55, 0.68, 1.0),
}

# Simplified continent center points (lat, lon) for vertex coloring
CONTINENT_CENTERS = {
    "africa":        (0, 20),
    "antarctica":    (-82, 0),
    "asia":          (35, 90),
    "europe":        (50, 15),
    "north_america": (45, -100),
    "south_america": (-15, -60),
    "australia":     (-25, 135),
}

# Approximate angular radius (degrees) for each continent's color region
CONTINENT_RADII = {
    "africa": 30,
    "antarctica": 25,
    "asia": 40,
    "europe": 20,
    "north_america": 30,
    "south_america": 25,
    "australia": 18,
}


def clear_scene():
    """Remove all objects from the scene."""
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)


def create_materials():
    """Create materials for ocean and each continent."""
    materials = {}

    # Ocean material
    mat = bpy.data.materials.new(name="Ocean")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = OCEAN_COLOR
    bsdf.inputs["Roughness"].default_value = 0.6
    materials["ocean"] = mat

    # Continent materials
    for name, color in CONTINENT_COLORS.items():
        mat = bpy.data.materials.new(name=f"Continent_{name}")
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes["Principled BSDF"]
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = 0.7
        materials[name] = mat

    return materials


def lat_lon_to_xyz(lat, lon, radius=1.0):
    """Convert latitude/longitude (degrees) to 3D coordinates."""
    lat_rad = math.radians(lat)
    lon_rad = math.radians(lon)
    x = radius * math.cos(lat_rad) * math.cos(lon_rad)
    y = radius * math.cos(lat_rad) * math.sin(lon_rad)
    z = radius * math.sin(lat_rad)
    return (x, y, z)


def angular_distance(lat1, lon1, lat2, lon2):
    """Approximate angular distance in degrees between two lat/lon points."""
    dlat = lat1 - lat2
    dlon = lon1 - lon2
    # Simple approximation (not haversine, but good enough for coloring)
    return math.sqrt(dlat * dlat + dlon * dlon)


def find_continent(lat, lon):
    """Determine which continent a lat/lon point belongs to (simplified)."""
    # Antarctica special case
    if lat < -60:
        return "antarctica"

    best = None
    best_score = float('inf')

    for name, (clat, clon) in CONTINENT_CENTERS.items():
        if name == "antarctica":
            continue
        dist = angular_distance(lat, lon, clat, clon)
        radius = CONTINENT_RADII[name]
        if dist < radius and dist < best_score:
            best = name
            best_score = dist

    return best


def create_globe(materials):
    """Create a UV sphere and assign continent colors to faces."""
    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=GLOBE_SUBDIVISIONS * 2,
        ring_count=GLOBE_SUBDIVISIONS,
        radius=GLOBE_RADIUS,
        location=(0, 0, 0),
    )
    globe = bpy.context.active_object
    globe.name = "Globe"

    # Smooth shading
    bpy.ops.object.shade_smooth()

    # Add all materials to the object
    globe.data.materials.append(materials["ocean"])
    material_indices = {"ocean": 0}
    for i, name in enumerate(CONTINENT_COLORS.keys()):
        globe.data.materials.append(materials[name])
        material_indices[name] = i + 1

    # Assign materials per face based on face center position
    mesh = globe.data
    for face in mesh.polygons:
        # Get face center in local space (already on unit sphere)
        cx, cy, cz = face.center
        # Convert to lat/lon
        r = math.sqrt(cx*cx + cy*cy + cz*cz)
        if r < 0.001:
            continue
        lat = math.degrees(math.asin(cz / r))
        lon = math.degrees(math.atan2(cy, cx))

        continent = find_continent(lat, lon)
        if continent and continent in material_indices:
            face.material_index = material_indices[continent]
        else:
            face.material_index = material_indices["ocean"]

    return globe


def add_atmosphere():
    """Add a slightly larger transparent sphere for atmosphere glow effect."""
    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=24,
        ring_count=16,
        radius=GLOBE_RADIUS * 1.05,
        location=(0, 0, 0),
    )
    atmo = bpy.context.active_object
    atmo.name = "Atmosphere"
    bpy.ops.object.shade_smooth()

    mat = bpy.data.materials.new(name="Atmosphere")
    mat.use_nodes = True
    mat.blend_method = 'BLEND' if hasattr(mat, 'blend_method') else None
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.6, 0.8, 1.0, 1.0)
    bsdf.inputs["Alpha"].default_value = 0.08
    bsdf.inputs["Roughness"].default_value = 1.0
    atmo.data.materials.append(mat)

    return atmo


def setup_lighting():
    """Add soft lighting suitable for a children's app aesthetic."""
    # Key light
    bpy.ops.object.light_add(type='SUN', location=(3, -3, 5))
    sun = bpy.context.active_object
    sun.name = "KeyLight"
    sun.data.energy = 3.0

    # Fill light
    bpy.ops.object.light_add(type='SUN', location=(-3, 3, 2))
    fill = bpy.context.active_object
    fill.name = "FillLight"
    fill.data.energy = 1.5


def export_globe():
    """Export the globe as .glb file."""
    filepath = os.path.join(OUTPUT_DIR, "globe.glb")
    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format='GLB',
        use_selection=False,
        export_apply=True,
    )
    print(f"Exported globe to: {filepath}")

    # Also save .blend file
    blend_path = os.path.join(OUTPUT_DIR, "globe.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    print(f"Saved blend file to: {blend_path}")


def main():
    print("=== kidGlobe: Generating stylized globe ===")
    clear_scene()
    materials = create_materials()
    globe = create_globe(materials)
    atmo = add_atmosphere()
    setup_lighting()
    export_globe()
    print("=== Globe generation complete ===")


if __name__ == "__main__":
    main()
