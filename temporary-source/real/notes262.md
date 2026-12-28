## Spell impact in three views

[Drag to compare](strike.html) · [Simulation log](strike262.log) · [Checks](verified262.log)

Each run starts with the same staged skirmish and cast, then runs the simulation at 20 ticks per second. The three roles use different observers. The gallery shows five frames per role at 0.45, 0.70, 0.95, 1.85 and 3.80 seconds. The two reviewers independently compared the strike and the last frame against round 258 with anonymous A/B labels. They scored the eight broader scenes separately. Poses, clouds, secondary attacks and vegetation can vary. Still frames cannot establish smooth motion or consistent performance.

### Round 259

[Gemini pairs](strikeAB259a.md) · [Claude pairs](strikeAB259b.md) · [Gemini broad](p259a.md) · [Claude broad](p259b.md)

The initial change spread hot gas outward, made the fire briefly more visible behind troops, enlarged tumbling sod and let the smoke and coals linger. Gemini chose B (259) in all six pairs, scoring marks 8 across all three views. Claude preferred B in five pairs, tied the overhead hit and scored all three marks 7. The wider fire covered the horse’s legs and some tiny red coals looked like noise. Broad hit feedback scored 7 and 6, marks 7 and 5.

### Round 260

[Gemini pairs](strikeAB260a.md) · [Claude pairs](strikeAB260b.md) · [Gemini broad](p260a.md) · [Claude broad](p260b.md)

A (260) shortened the round glint and aligned contact and sparks. Three existing fragments became smoke trails rising from the rim. More of the broken ground retains heat. Claude preferred A for all six pairs, Gemini chose A in five with a tie for first-person marks. Both scored the close-up scars lower for realism than the earlier build. Broad hit feedback scored 6 and 6, marks 6 and 5.

### Round 261

[Gemini pairs](strikeAB261a.md) · [Claude pairs](strikeAB261b.md) · [Gemini broad](p261a.md) · [Claude broad](p261b.md)

B (261) separated hotter pockets of flame with soot, pushed dust out ahead of the flames and strengthened the short reflection on nearby surfaces. Heat retreats into clusters as fractures cool. Claude preferred the old hit in all three views and the new marks in all three. Gemini chose B in all six pairs but also flagged mottling and washed-out contrast. Broad hit feedback scored 5 and 6, marks 6 and 5.

### Round 262

[Gemini pairs](strikeAB262a.md) · [Claude pairs](strikeAB262b.md)

A (262) restores the cleaner flame from 260, keeps the faster dust front and clustered cooling from 261, and moderates the light pulse. Both reviewers chose A in every pair. Gemini scored the three hits 7, 7 and 8, Claude 7, 7 and 6. Marks scored 8 from Gemini and 7 from Claude in each view. Both rated the hero scar one point lower for photographic realism. The pale slabs still read like lava. In the crowded broad scenes, both rated hit feedback 6. These changes reuse existing mesh, light and particle budgets. The cost of additional shading has not been profiled.

## Strike motion and sound

[Native contact log](contacts142262.log) · [Headless stereo capture](march259.wav) · [Channel measurements](audio259.log) · [Graphics checks](final262/graphics.log)

The native test samples stagger, contact effects and footstep timing in each role. The separate 8.08 second stereo test in round 259 used scripted calls to the game’s sound bank. Direction changed channel balance by about 5.1 dB. Hooves measured 14.87 dB quieter at 12 metres than at 3 metres. This verifies panning and attenuation. Neither screenshot reviewer rated how the game sounds.

The headless browser runs use muted audio and logged unsupported sample playback and a shutdown allocator warning. A native shader compilation error surfaced during development when a fragment tried to change an input from the vertex stage. It was corrected using a local value and the full suite was rerun. Older trial logs that span edits are excluded from final counts.
