# Old Era Attack sound effects

The original 28 one-shot mixes use recordings released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The artists and original archives are listed below. The game ships the finished Ogg files and plays them locally.

| Artist and source | Recordings used | Archive for rebuilding |
| --- | --- | --- |
| artisticdude · [RPG Sound Pack](https://opengameart.org/content/rpg-sound-pack) | Swings, unsheathing, interface, coin, magic and ringing metal | [pack.zip](https://opengameart.org/sites/default/files/rpg_sound_pack.zip) |
| Kenney Vleugels · [50 RPG sound effects](https://opengameart.org/content/50-rpg-sound-effects) | Footsteps, cloth, book, chop, belt and metal hardware | [kenney.zip](https://opengameart.org/sites/default/files/RPGsounds_Kenney.zip) |
| rubberduck · [80 CC0 RPG SFX](https://opengameart.org/content/80-cc0-rpg-sfx) | Creature roars, fire, spells, metal, wood, gems, coins and stones | [fantasy.zip](https://opengameart.org/sites/default/files/80-CC0-RPG-SFX_0.zip) |

Put the three archives under `.tmp/kenney/` using the filenames in the right column. Run `python3 sfx/mix.py` from the repository root with NumPy and SoundFile 0.13 or later. Each layer specifies its original filename stem, delay in seconds, playback speed and gain. The script trims leading silence, resamples to 44.1 kHz, shapes the transients, mixes the layers and generates a sample reel in `.tmp/kenney/preview.wav`.

Run `python3 -m sfx.surface` after the base mixes to build six road and water footfalls, six paired hoof contacts with staggered toe strikes and two match endings. These layer the existing steps with synthesized spray, rising bubble tones, grit, drums, strings and bells from the game’s instrument library.

Run `godot --headless --script tests/test_sound.gd` to check decoding, visibility, variation, footsteps, muting and the battle voice limit.
