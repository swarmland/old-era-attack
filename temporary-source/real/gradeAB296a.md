### Pair Scores (Weight/Contact, Realism; 1–10)

- **firstcrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Afirstcrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Bfirstcrest.png)) — A: 5, 6 | B: 6, 6 — **B.** Wider spacing pulls foreground blue soldiers off the horses' hindquarters; boots and the tan horse's hind hooves plant more cleanly on rock and grass.
- **herocrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Aherocrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Bherocrest.png)) — A: 5, 5 | B: 6, 6 — **B.** B clears A's crowding: the right bay horse's muzzle steps back from the central hero's shield, and infantry stand clear of horse tails with cleaner boot-to-rock contact.
- **armycrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Aarmycrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Barmycrest.png)) — A: 5, 6 | B: 6, 6 — **B.** Overhead legibility improves clearly; terrain gaps separate all four columns and their ground shadows on the rocky crest.
- **firstmarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Afirstmarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Bfirstmarch.png)) — A: 4, 5 | B: 4, 5 — **Tie.** Visually identical. Rightmost soldier's crest boots lack tight contact shadow, shield arms look rigid, and compact horses read small behind foreground infantry.
- **heromarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Aheromarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Bheromarch.png)) — A: 5, 6 | B: 5, 6 — **Tie.** Visually identical. Long shadows anchor hooves and boots on the slope, but the central plumed hero crowds/clips beside the lower-left orange horse.
- **armymarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Aarmymarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/gradeAB296a/Barmymarch.png)) — A: 5, 6 | B: 5, 6 — **Tie.** Visually identical. Directional shadows ground the formation on the rocky mound, while tight horse columns compress overhead legibility around the central hero.

### Regressions
Minor regression in B `herocrest`: wider spacing puts the top-left dark horse on a steeper slope, accentuating its rigid, straight-legged uphill body pitch compared to A's flatter crest (and cropping bottom-right units). No regressions in march pairs.

### Top Two Changes
1. **Slope-adaptive leg IK and contact AO:** Bend horse knees/hocks and human ankles on steep terrain instead of rigidly tilting horse bodies, and strengthen dark boot/hoof contact shadows.
2. **Match march spacing and horse scale:** Carry B's wider rest spacing into marching columns to fix hero-horse clipping, and slightly enlarge horses relative to armored infantry.
