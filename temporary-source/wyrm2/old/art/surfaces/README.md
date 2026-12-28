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

The 4096 × 384 `horizon.png` stores distant terrain projected onto a cylinder with alpha coverage at the skyline. The sky, water and metal shaders share it. This layer has no collision or sight data.
