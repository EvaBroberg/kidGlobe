# kidGlobe

A child-friendly educational Flutter app where kids explore the world by spinning an interactive globe, tapping continents, and learning about animals through spoken facts.

## Quick Start

```bash
# Install dependencies
flutter pub get

# Run on connected Android device or emulator
flutter run

# Run tests
flutter test
```

Requires Flutter 3.10+ with null safety.

## How It Works

1. App opens directly into a full-screen interactive globe
2. Child spins the globe with their finger (inertia + idle rotation)
3. Child taps a continent on the globe
4. App speaks the continent name aloud via TTS
5. Smooth zoom transition into a flat continent map view
6. Continent screen shows animals native to that region
7. Tapping an animal speaks its name and kid-friendly facts
8. Large back arrow returns to the globe

## Packages

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management — clean, testable, minimal boilerplate |
| `go_router` | Declarative navigation with URL-based routing |
| `flutter_tts` | Device-native text-to-speech for spoken content |
| `vector_math` | 3D math primitives (used transitively, declared explicitly) |
| `equatable` | Value equality for model classes |
| `mocktail` | Mock generation for widget tests |

## Project Structure

```
lib/
  main.dart                          # Entry point
  app/
    app.dart                         # MaterialApp setup
    router.dart                      # GoRouter configuration
  core/
    audio/tts_service.dart           # TTS abstraction with sequencing
    theme/app_theme.dart             # Colors, sizes, durations
    logging/app_logger.dart          # Structured logging
    utils/geo_utils.dart             # Lat/lon math, hit detection
  features/
    globe/
      globe_screen.dart              # Main globe view with gestures
      globe_painter.dart             # CustomPainter rendering the globe
    continent/
      continent_screen.dart          # Continent map with animal cards
      continent_map_painter.dart     # Continent outline renderer
    animal/
      animal_card.dart               # Tappable animal widget with bounce
      animal_info_panel.dart         # Slide-up fact panel
  data/
    models/
      continent.dart                 # Continent data model
      animal.dart                    # Animal data model
    repositories/
      content_repository.dart        # Loads JSON data, provides Riverpod providers
assets/
  data/
    continents.json                  # 7 continents with boundary polygons
    animals.json                     # 28 animals with facts
  models/globe/                      # Globe .glb assets (placeholder)
  models/animals/                    # Animal .glb assets (placeholder)
tool/
  blender/
    generate_globe.py                # Blender script for globe mesh
    generate_animal.py               # Blender script for animal meshes
    export_all.py                    # Batch .blend -> .glb exporter
    README_BLENDER.md                # Pipeline documentation
test/
  unit/
    models_test.dart                 # Model serialization tests
    geo_utils_test.dart              # Lat/lon math and hit detection tests
  widget/
    app_smoke_test.dart              # App launch smoke test
    globe_screen_test.dart           # Globe rendering and gesture tests
    continent_screen_test.dart       # Continent screen, animal tap, TTS tests
```

## Continent Hit Detection

The globe is rendered using `CustomPainter` with orthographic projection. When a child taps:

1. **Screen-to-sphere**: The tap position is converted from screen coordinates to a point on the unit sphere by inverting the orthographic projection
2. **Sphere-to-latlon**: The 3D sphere point is un-rotated (reversing current rotation state) and converted to latitude/longitude
3. **Point-in-polygon**: Each continent has a boundary polygon defined in lat/lon coordinates. A ray-casting algorithm tests whether the tap point falls inside any continent polygon
4. **Special case**: Antarctica is detected by latitude threshold (< -60 degrees) since it wraps around the pole

Debug overlay (enable with `AppLogger.configure(debugOverlay: true)`) shows detected lat/lon and marks the tap point on the globe in red.

## Animal Choices

Each continent has 4 animals chosen for geographic accuracy and child appeal:

| Continent | Animals | Notes |
|---|---|---|
| **Africa** | Lion, African Elephant, Giraffe, Zebra | Classic savanna megafauna, all sub-Saharan |
| **Antarctica** | Emperor Penguin, Leopard Seal, Orca, Snow Petrel | True Antarctic species (not Arctic) |
| **Asia** | Tiger, Giant Panda, Orangutan, Asian Elephant | Distributed across South/Southeast/East Asia |
| **Europe** | Red Fox, Brown Bear, Hedgehog, Eurasian Lynx | Native European species, not introduced |
| **North America** | Bison, Raccoon, Moose, Bald Eagle | Iconic North American wildlife |
| **South America** | Llama, Jaguar, Capybara, Toucan | Andes + Amazon representation |
| **Australia** | Kangaroo, Koala, Wombat, Platypus | Endemic Australian marsupials + monotreme |

All facts are verified, age-appropriate, and written for children ages 3-7.

## How to Add a New Animal

1. Add an entry to `assets/data/animals.json`:
   ```json
   {
     "id": "unique_id",
     "name": "Display Name",
     "continentId": "africa",
     "species": "Genus species",
     "facts": ["Fact 1.", "Fact 2.", "Fact 3."],
     "mapX": 0.5,
     "mapY": 0.5,
     "modelAsset": "assets/models/animals/name.glb",
     "thumbnailAsset": null,
     "voiceLabel": "Display Name",
     "habitatNote": "Where it lives"
   }
   ```
2. `mapX`/`mapY` are 0.0–1.0 normalized positions on the continent screen
3. Optionally add an emoji mapping in `animal_card.dart` `_animalEmoji`
4. Hot-restart the app — no code changes needed

## How to Replace Placeholder Assets with Blender Exports

The app currently uses emoji placeholders for animals and `CustomPainter` for the globe. To upgrade to 3D assets:

1. Install Blender 3.6+ or 4.x
2. Generate assets:
   ```bash
   # Globe
   blender --background --python tool/blender/generate_globe.py

   # All sample animals
   blender --background --python tool/blender/generate_animal.py -- --all

   # Or a specific animal
   blender --background --python tool/blender/generate_animal.py -- --animal lion
   ```
3. Refine meshes in Blender as desired
4. Export to app assets:
   ```bash
   blender --background --python tool/blender/export_all.py
   ```
5. Add `model_viewer_plus` to `pubspec.yaml` for in-app GLB rendering
6. Update `AnimalCard` to render `.glb` models instead of emoji

## Blender Pipeline

See `tool/blender/README_BLENDER.md` for full details.

**Globe script** (`generate_globe.py`): Creates a UV sphere with per-face material assignment based on lat/lon-to-continent mapping. Each continent gets its matching app theme color.

**Animal script** (`generate_animal.py`): Parameterized procedural generator — each animal is defined by body proportions, head offset, colors, limb count, and features (ears, tail). Produces cute low-poly meshes (~400-600 triangles). Available animals: lion, penguin, tiger, fox, kangaroo, bison, llama.

**Export script** (`export_all.py`): Finds all `.blend` files in the pipeline directory and exports them as `.glb` to the correct `assets/models/` subdirectory.

## Limitations & Future Improvements

### Current Limitations
- **Globe rendering**: Uses 2D `CustomPainter` with orthographic projection rather than a true 3D engine. Continent shapes are simplified polygons, not geographically precise borders
- **Animal visuals**: Emoji placeholders until Blender assets are generated and integrated
- **TTS**: Requires device TTS engine; quality varies by device/OS version
- **Continent boundaries**: Simplified polygon approximations — some coastal taps may register as ocean

### Future Improvements
- Integrate GLB 3D models via `model_viewer_plus` or custom renderer
- Add more animals per continent (6-8 each)
- Add ambient sounds (ocean, jungle, arctic wind)
- Add simple mini-games per continent
- Improve continent boundary precision with detailed GeoJSON data
- Add accessibility features (high contrast mode, larger text options)
- Localization for multiple languages
- Idle animations for animal characters

## Performance Notes

- Globe repaints at 60fps via `AnimationController` with minimal overdraw
- Continent boundary polygons are kept small (5-15 points each) for fast hit detection
- All content loads from local JSON — no network dependency
- Assets are lazy-loaded per continent screen
- Portrait-only orientation lock prevents layout recalculation
