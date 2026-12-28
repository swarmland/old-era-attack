# Blind A/B review: slope formations

**Firstcrest (first-person, slope)**
- A: weight 6, realism 5. B: weight 6, realism 6.
- Visible clue: In A the mound is a smooth grey dome that looks like rubber. B adds rocky breakup and grass tufts, so the ground looks like real terrain. Foot contact is about the same in both.
- **Pick: B**

**Herocrest (oblique, crest)**
- A: weight 6, realism 6. B: weight 6, realism 6.
- Visible clue: Horse stances, hoof placement and shadows look the same in both. B's ground is slightly brighter, which is likely just a lighting change.
- **Pick: Tie**

**Armycrest (overhead)**
- A: weight 7, realism 5. B: weight 5, realism 6.
- Visible clue: A puts heavy black blob shadows under every unit. They anchor the units and make the rows easy to read, but they look like holes in the ground. B uses softer, directional shadows that look more natural, but the units seem lighter and slightly harder to separate from the rock.
- **Pick: A for weight and overhead readability, B for realism**

**Herobank (oblique, bank)**
- A: weight 6, realism 6. B: weight 6, realism 6.
- Visible clue: Hooves on the grey and chestnut horses sit on the ground the same way in both. Shadow density is comparable.
- **Pick: Tie**

**Firstmarch (first-person, walking)**
- A: weight 5, realism 5. B: weight 5, realism 6.
- Visible clue: The far skyline soldier's boots meet the ridge in both. B's hill is fuller and has more surface texture. In both, foot soldiers stand almost as tall as mounted riders, so the horses look like ponies. B also shows a thin stray line, possibly a blade, beside that soldier's feet.
- **Pick: B (slightly)**

**Heromarch (oblique, walking)**
- A: weight 6, realism 6. B: weight 6, realism 6.
- Visible clue: Horse rumps and hoof contact look the same. Pebble detail differs a little, likely just texture variation.
- **Pick: Tie**

## Regressions
- **B, overhead:** grounding and readability are weaker in the army view because the contact blobs are gone.
- **A:** no clear regression, but its blob shadows look artificial.
- **Both:** the size problem (soldiers nearly as tall as riders) is still there.

## Top two changes
1. Replace A's opaque blobs with tight, soft contact shadows at hooves and feet. This keeps overhead readability without the "pits" look, and fixes B's floating units.
2. Fix the human-to-horse scale: make the horses bigger or the infantry smaller, so mounted units look heavy and readable.
