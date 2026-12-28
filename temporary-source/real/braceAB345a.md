**Overview**
Lighting, materials, terrain, and framing are unchanged between A and B. Crest pairs are identical except tiny idle-animation phase shifts; real differences appear only in march spacing and stride phase (overall **tie**: one slight win each, four ties).

**Pairwise Review**
- **First-person crest** ([Afirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Afirstcrest.png), [Bfirstcrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Bfirstcrest.png)) — **Tie**
  Weight & grounding: A 5.5/10, B 5.5/10 | Photographic realism: A 6/10, B 6/10
  Clue: Only the center soldier's sword tilts up in B. Both show thin boot contact shadows on boulders, horse ears sprouting from soldier two's helmet, and stiff grass piercing rock.
- **First-person march** ([Afirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Afirstmarch.png), [Bfirstmarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Bfirstmarch.png)) — **B**
  Weight & grounding: A 4/10, B 4.5/10 | Photographic realism: A 5.5/10, B 6/10
  Clue: B separates the center shield from the grey rider's, shows a clearer bent-knee stride with lifted heel, and crops the far-left soldier less. Both leave the far-right crest soldier stiffly upright with narrow feet.
- **Hero follow crest** ([Aherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Aherocrest.png), [Bherocrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Bherocrest.png)) — **Tie**
  Weight & grounding: A 5.5/10, B 5.5/10 | Photographic realism: A 6.5/10, B 6.5/10
  Clue: Only slight horse neck-arch idle shifts differ (tan, grey, center-right brown). Steep uphill horse pitch, cramped hind legs, and tight crowding around the hero's shield match.
- **Hero follow march** ([Aheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Aheromarch.png), [Bheromarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Bheromarch.png)) — **A**
  Weight & grounding: A 5.5/10, B 5/10 | Photographic realism: A 6.5/10, B 6/10
  Clue: B adds slight room beside the second blue soldier, but crowds a red infantryman into the fourth red horse's right flank and stirrup (white-X tabard and sword jutting from its side).
- **Army command crest** ([Aarmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Aarmycrest.png), [Barmycrest.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Barmycrest.png)) — **Tie**
  Weight & grounding: A 7/10, B 7/10 | Photographic realism: A 6.5/10, B 6.5/10
  Clue: Identical beyond micro horse-head angles; directional shadows anchor units well, though the circular pond and cobble road read slightly miniature.
- **Army command march** ([Aarmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Aarmymarch.png), [Barmymarch.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/braceAB345a/Barmymarch.png)) — **Tie**
  Weight & grounding: A 6/10, B 6/10 | Photographic realism: A 6.5/10, B 6.5/10
  Clue: Both pile cavalry nose-to-tail into the north boulder; B shifts the trailing red soldier farther back while squeezing the adjacent soldier against the rear horse's flank.

**Regressions**
In B's marches: red infantry clipping into the fourth horse's flank (hero/army march), center soldier's trailing boot overlapping the chestnut horse's chest, and extra horse clutter under its belly (first-person march).

**Two Changes**
1. **Slope-aware IK and contact AO**: Deepen boot/hoof contact shadows, add uphill torso lean with bent-arm shield holds, and clamp horse slope pitch.
2. **Formation avoidance buffers**: Enforce horse-infantry and boulder clearance radii during marches to stop flank clipping, nose-to-tail bunching, and tangencies.
