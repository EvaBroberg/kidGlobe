# kidGlobe Blender Asset Pipeline

## Overview

This folder contains Blender Python scripts for generating stylized low-poly 3D assets
for the kidGlobe app. Assets are exported as `.glb` (glTF Binary) for mobile compatibility.

## Requirements

- Blender 3.6+ (LTS recommended) or Blender 4.x
- Run scripts via: `blender --background --python <script.py>`

## Scripts

| Script | Purpose |
|---|---|
| `generate_globe.py` | Creates a stylized Earth globe with colored continent regions |
| `generate_animal.py` | Creates a parameterized low-poly animal base mesh |
| `export_all.py` | Batch exports all .blend files in the pipeline to .glb |

## Art Direction

- **Style**: Cute, rounded, low-poly (200–800 triangles per animal)
- **Colors**: Soft pastels, warm tones, no harsh contrasts
- **Proportions**: Slightly oversized heads, small bodies (chibi/kawaii influence)
- **Materials**: Solid colors or simple gradients, no complex textures
- **Target**: Mobile GPU, 60fps on mid-range Android devices

## Workflow

1. Run `generate_globe.py` to create the globe mesh
2. Run `generate_animal.py --animal lion` (etc.) for each animal
3. Manually refine in Blender if desired
4. Run `export_all.py` to batch export to `assets/models/`

## Integration with Flutter

The app currently uses `CustomPainter` for the globe and emoji placeholders for animals.
When `.glb` assets are ready, they can be loaded with the `model_viewer_plus` package
or rendered to sprite sheets for lightweight 2D display. The `Animal.modelAsset` field
in the JSON data already points to the expected asset paths.
