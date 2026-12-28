Read in A/B pairs. R = impact mark readability, P = how believable the burn looks as a photo (scores out of 10).

| Pair | A (R/P) | B (R/P) | Preference |
|---|---|---|---|
| first | 7/6 | 7/6 | Tie |
| hero | 6/6 | 6/6 | Tie |
| army | 8/5 | 5/7 | A, narrowly |
| close | 7/6 | 7/6 | Tie |
| field | 8/5 | 5/6 | A |
| road | 7/5 | 4/6 | A |

**Details that prove viewing**
- **first and hero:** Both versions are nearly identical. A ring of pale rocks surrounds a red ember lattice on the dirt path, with grey smoke rising toward the mountains. In B the rocks are slightly bigger and warmer, and the smoke is darker. In hero, the green-robed mage blocks the right half of the mark in both.
- **close:** Both show the same fireball and orange embers. B's flying chunks are a bit larger and darker. Both have a hard horizontal cut through the flames at the horizon line.
- **army and field:** This is the only real difference. A has a large black soot disc, about twice the width of the rock ring, sitting between the boulder and the cobble road. B has only a small brown scorch around the rocks.
- **road:** In A, black soot spreads between the infantry and the cavalry and onto the cobbles. B's lighter brown smoke patch is almost lost under the units.

**Artifacts**
- **Repetition:** The rim rocks look alike and sit evenly around the ring. They seem to rest on top of the ground rather than being half-buried.
- **Ember texture:** The lattice looks like a tiled red mesh, still evenly bright at 1.75s. It doesn't fade to grey ash.
- **Grass:** Blades right next to the mark aren't scorched.
- **A's soot:** It's an even, fully opaque disc with a smooth edge. It wipes out the grass and dirt detail under it and reads as an oil stain.
- **close:** The flame cut is visible at the horizon line.
- Scale looks fine.

**Fixes**
1. **Rework A's soot:** Darken the ground underneath instead of covering it, so the grass and dirt stay visible. Fade it out from the centre, break up the edge with noise, and make it about 1.3× the size of B's scorch. That keeps A's readability with B's realism.
2. **Rework the crater:** Vary the rim rocks' size and rotation, sink them into the ground and use fewer. Replace the even ember lattice with scattered hot spots that fade over a grey ash centre, and singe or bend nearby grass. Also fix the cut through the flames.
