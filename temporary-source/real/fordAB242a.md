**Overall:** Prefer **B** across all six pairs (A: 3–5/10; B: 6–8/10).

**Pairwise Water Realism (1–10)**
- **First-person bend (A 4, B 7 — B):** B shows cool sky Fresnel reflection, crisp wave normals, clearer pebbled depth, and subdued bank edges. A looks murky teal with yellow-brown reflection speckle near stones and thick airbrushed bank foam.
- **Hero bend (A 4, B 6 — B):** B displays slate-blue sky reflection, sharper ripples, muted depth, and tighter foam. A looks flat turquoise with pale blotches and broad chalky foam ribbons.
- **Army bend (A 4, B 7 — B):** B shows cool sky reflectance, fine ripples, clearer riverbed stones, darker pool depth (top left), and broken edge foam; A is saturated teal with wide cloudy bank bands.
- **First-person pool (A 3, B 8 — B):** B renders crisp rippled reflections of the blue figure, reeds, and sky over deep dark water. A lacks scene reflection, looks murky cyan, and has grass piercing pool center.
- **First-person ford (A 5, B 7 — B):** B has cool sky reflection on the left stream, crisper normals, clearer rocky depth, and frothy stone-gap foam; A shows milky turquoise gaps and hazy foam.
- **Army ford (A 4, B 7 — B):** B shows cool sky tint, fine ripples, sharper riverbed detail, and broken froth around stones; A looks overly teal with fuzzy continuous bank foam.

**Artifacts & Regressions**
- **B:** Aliased pale horizontal specular dashes on ripples (hero bend); slight near-stone reflection speckle and faint outlined gray patches by left lily pads (first-person bend); bright lower-right bank foam (overhead).
- **A:** Grass piercing pool center; dark flat squares on lower-left foam (first-person bend); heavy chalky shoreline foam.
- **Both:** Dry stone/rock waterlines; matte lily pads without contact shadows or meniscus.

**Top Two Fixes**
1. **Waterline contact:** Add dark glossy wet margins on rocks/banks, lily-pad contact shadows/meniscus, and break up linear bank foam.
2. **Reflection & specular filtering:** Smooth aliased ripple speculars (hero bend), filter near-stone reflection speckle, and remove outlined gray patches.
