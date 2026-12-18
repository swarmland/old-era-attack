# Sundered Vale materials

These textures and sky panorama come from [Poly Haven](https://polyhaven.com/license) under CC0. The files are bundled for offline use.

| Map | Source |
| --- | --- |
| Turf | [Leafy Grass](https://polyhaven.com/a/leafy_grass) |
| Soil | [Grass Path 3](https://polyhaven.com/a/grass_path_3) |
| Paving | [Cobblestone Floor 08](https://polyhaven.com/a/cobblestone_floor_08) |
| Rock | [Rock Face 03](https://polyhaven.com/a/rock_face_03) |
| Masonry | [Castle Wall Slates](https://polyhaven.com/a/castle_wall_slates) |
| Wood | [Weathered Planks](https://polyhaven.com/a/weathered_planks) |
| Bark | [Bark Brown 02](https://polyhaven.com/a/bark_brown_02) |
| Sky | [Kloofendal 48d Partly Cloudy Pure Sky](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) |

Each material uses the 1K diffuse and OpenGL normal JPEG pair. The panorama is the 2K Radiance HDR. Keep the original filenames for the lookup in `surface_maps.gd` and the sky setup. Blender generates the mesh kit and Godot applies the surfaces at runtime.

Run `python3 art/bake_range.py` with NumPy to regenerate both local landscapes. The game ships the generated PNGs and runs without Python. The 1024 × 512 `vale_range.png` stores height, slope normal X/Z and sun visibility in linear RGBA. The mountain mesh and the water reflection pass both sample this field across the den from (−22, −68) to (22, −46). Keep its bounds and height scale in sync with `range.gdshaderinc` and `landscape.gd`.

The 6144 × 576 `horizon.png` stores distant terrain projected onto a cylinder with alpha coverage at the skyline. The sky, water and metal shaders share it. This layer has no collision or sight data.

## Original terrain and creature materials

The following textures are generated locally. The game uses the bundled files directly. Regenerate them only when changing the corresponding generator or map geometry. Run the scripts from the project root.

| Generator | Output and use |
| --- | --- |
| `python3 art/bake_watershed.py` | `watershed.png` stores signed distance to the playable coast in R, ground slope in GB and moisture in A. Two texels span a metre. Rebuild after changing island polygons or map dimensions. |
| `python3 art/bake_range.py` | Alongside the height field and horizon, `cirque.png` stores snow cover, sky visibility, runoff and iron staining. Water flows down the eight neighbouring cells. Sky visibility integrates 256 directions. |
| `python3 art/bake_swell.py` | `swell.png` stores two wave slopes and two shallow seabed light patterns from a periodic 12 m wave field. The ocean and reflection shaders sample the same slopes. |

Use Python 3.10 or newer with NumPy for these three scripts. The RGBA channels are linear data, including alpha. Keep them out of color conversion and transparency edge cleanup.

The following Blender Cycles bakes use procedural geometry and a fixed seed per script. Each accepts an optional output path, resolution and sample count after `--`. The bough generator takes a directory as its output path. The default outputs live in this directory.

```sh
blender -b --factory-startup -P art/bake_sward.py
blender -b --factory-startup -P art/bake_shingle.py
blender -b --factory-startup -P art/bake_boughs.py
blender -b --factory-startup -P art/bake_ashlar.py
blender -b --factory-startup -P art/bake_ashlar.py -- art/surfaces/limestone.png 1024 32 relief
blender -b --factory-startup -P art/bake_carapace.py
```

The linear limestone relief stores XY normals in RG and height over mortar in B. The meadow and limestone tiles cover 4.8 m and the gravel covers 3.8 m. The leaf masks place the stem at the top of the texture. Potato uses procedural branch masks with coverage in red, while higher presets read the baked alpha. The overlapping plates share one texture across the dragon and hatchlings. Their animation parameters remain independent.

Run `make graphics` on a machine with a display after changing shader inputs. A material can link on one graphics driver and exceed the texture limit on another. The Compatibility renderer also reserves slots for engine textures.

## Summit relief

Regenerate `ledge.png` with `godot --headless --path . --script tools/bake_summit.gd`
after changing the summit profile or fragment mesh. Each pixel samples
the centre of a cell in summit-local XZ. Red stores sky visibility, green
measures distance from a fracture, blue varies plate tone and alpha encodes
stone height above the smooth profile in half metres. Keep all channels
linear and preserve the original 512 × 512 grid. The grass, body shadows
and rock material share this data. Foot placement still uses the triangles.
