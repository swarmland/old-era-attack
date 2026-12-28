**Summary**
Terrain, rocks, wet-edge darkening, water depth, and suspended foam show no clear differences between builds beyond minor frame-time drift (e.g., falling leaves). Both show good teal clarity, visible riverbed pebbles, wet banks, and reed/hero reflections, but share blocky stepping stones, uniform bank foam, soft SSR artifacts, and an abrupt flat grey upstream cutoff. Only **B's water surface** changes visibly, adding artificial parallel horizontal wave banding at oblique angles. **Overall: A** (4 A, 2 Tie).

**Pair Scores — Water/Terrain/Photorealism (/10)**

1. **First-Person Bend** ([Afirstbend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Afirstbend.png) vs [Bfirstbend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Bfirstbend.png)) — **A** (`A 7.0/6.5/6.0`, `B 6.0/6.5/5.5`)
   - *Clue:* Beyond the stones (upper left), B shows regular parallel horizontal ripple stripes while A stays smoothly broken. Foreground depth, reed reflections, wet bank, and foam match.

2. **First-Person Ford** ([Afirstford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Afirstford.png) vs [Bfirstford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Bfirstford.png)) — **A** (`A 7.0/6.0/6.0`, `B 5.5/6.0/5.0`)
   - *Clue:* Left of the crossing, B's open water has tight corduroy-like horizontal ridges breaking reflection realism; A's wavelets vary organically. Gap foam, wet stone bases, and faceted rocks match.

3. **Hero Bend** ([Aherobend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Aherobend.png) vs [Bherobend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Bherobend.png)) — **A** (`A 7.0/6.5/5.5`, `B 5.0/6.5/4.5`)
   - *Clue:* Upstream past the ford, B shows stark bank-to-bank horizontal corrugations up to the flat grey expanse; A has softer irregular ripples. Foreground depth, reeds, and bank foam match aside from phase.

4. **Hero Ford** ([Aheroford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Aheroford.png) vs [Bheroford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Bheroford.png)) — **A** (`A 7.0/6.5/5.5`, `B 5.5/6.5/4.5`)
   - *Clue:* Beyond the hero, B's higher-contrast parallel cross-channel bands look procedural versus A's broken wavelets. Foreground SSR hero reflection, shoreline foam, dirt track, and rock pond match.

5. **Army Bend** ([Aarmybend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Aarmybend.png) vs [Barmybend.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Barmybend.png)) — **Tie** (`A 7.5/7.5/6.5`, `B 7.5/7.5/6.5`)
   - *Clue:* Top-down angle hides grazing banding; teal depth, pebbles, wet shoreline, bridge integration, and foam appear visually identical.

6. **Army Ford** ([Aarmyford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Aarmyford.png) vs [Barmyford.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bendAB367a/Barmyford.png)) — **Tie** (`A 7.5/7.5/6.5`, `B 7.5/7.5/6.5`)
   - *Clue:* Water clarity, rock-gap foam, lily pads, wet edges, and terrain match closely, differing only by minor timing drift (drifting orange leaf).

**Regressions**
- Build B regresses oblique water realism across all four first-person/hero views via periodic horizontal wave striping that hurts ripple scale and grazing reflections.

**Two Changes**
1. **Fix ripple anisotropy:** Remove B's periodic cross-channel wave band and layer multi-scale, flow-warped normals so oblique reflections break organically.
2. **Improve shoreline/upstream blending:** Vary stepping-stone silhouettes with directional wake foam and blend the stream smoothly into the distant flat grey water with reeds and gradual depth haze.
