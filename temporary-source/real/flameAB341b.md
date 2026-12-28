# Spell impact and scar review: builds A and B

I looked at all twelve images. In every pair the camera, characters and HUD are identical. The differences are in two places: how much the impact glows, and how thick the smoke is afterwards.

| Pair | A feedback | A realism | B feedback | B realism | Pick |
|---|---|---|---|---|---|
| First person, hit | 9 | 6 | 7 | 8 | **B** |
| First person, scar | 8 | 7 | 7 | 7 | Tie |
| Hero follow, hit | 8 | 6 | 7 | 8 | **B** |
| Hero follow, scar | 7 | 7 | 7 | 7 | Tie |
| Army command, hit | 9 | 7 | 6 | 7 | **A** |
| Army command, scar | 7 | 6 | 8 | 7 | **B** |

**Concrete visible clues**

- **First-person hit:** In A, the glow turns the whole oak canopy yellow and gives the horizon a pink-gold haze. It reads clearly, but it looks like heavy bloom, not real firelight. In B the tree stays green and the sky stays neutral. The fireball's core, the rim light on the horse and the ember pile all look the same in both. B sits in the scene better.
- **First-person scar:** A's smoke column is darker and denser, and there's a grey haze over the central trees. B's plume is lighter and more see-through. The scorched ground, ember chunks, bodies and dark soil patch are identical. A shows the burn more strongly, but B's smoke looks just as believable, so neither wins overall.
- **Hero follow hit:** A spreads a warm wash over the grass and lights the horse gold. The fire core is muddy, with green showing through. B has a cleaner, defined orange fireball, and the rider's red shield is easy to read. A shows the area of effect better, but B looks more real and is easier to read.
- **Hero follow scar:** These are almost identical. A's smoke trail to the right of the fallen horse is slightly denser. The ground scar, debris and lighting are the same.
- **Army command hit:** A lays a golden pool of light about 200 px wide on the grass, which you can see easily from RTS height. B shrinks this to a small orange core that blends in with the unit markers and damage numbers (-113, -75). At this distance, A's feedback is clearly better.
- **Army command scar:** A has a grey smoke smear across the crater and the right-hand body. In B the crater edge, the scattered debris and the soldier lying at the right are all sharper. B is easier to read.

**Regressions**

- **B:** The glow is much weaker in army command view, so the hit is noticeably harder to spot at strategic zoom. This is the main regression.
- **A:** In first person, the bloom bleeds onto the trees and sky, which flattens the scene's lighting and hurts realism.

**The two changes I can see**

1. **Glow strength and reach are lower in B** in all three hit views.
2. **Scar smoke is thinner and more transparent in B.**

The ground scar decals, debris, bodies and color grading are the same in both builds.

**Recommendation:** Go with B's contained, realistic lighting in first person and hero follow view. Bring back A's wider light pool in army command view, or scale the glow with camera height. B's lighter scar smoke can stay.
