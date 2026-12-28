**Winner: Build A** (narrowly; Build B improves windup/contact clearance but suffers a severe follow-through regression).

**Scores (1–10; judged strictly from stills, without inferring playback smoothness):**
- **Build A:** Pose authenticity 6 | Visual continuity 7 | Photographic realism 6
- **Build B:** Pose authenticity 5 | Visual continuity 4 | Photographic realism 5

**Comparison:**
Both share identical game-engine lighting, textures, static horse footing, minimal torso coil, and an abrupt 0→33 ms arm lift, limiting weight and full-body mechanics. A maintains a readable clockwise slash arc across all samples, though its blade runs cramped near helmet, neck, and leg. B achieves cleaner mid-swing silhouettes and shield clearance, but breaks continuity and realism when the blade vanishes into the mount at 242 ms.

**Pair diagnostics:**
- **Idle ([Aidle.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Aidle.png) / [Bidle.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Bidle.png)):** Identical upright guard, grounded stance, clean gear clearance.
- **Start, 0 ms ([Astart.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Astart.png) / [Bstart.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Bstart.png)):** Both match idle cleanly with no premature pop.
- **Wind, 33 ms ([Awind.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Awind.png) / [Bwind.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Bwind.png)):** B holds the vertical blade clearly ahead of the helmet brim; A crowds it across the rider's face/brim.
- **Contact, 83 ms ([Acontact.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Acontact.png) / [Bcontact.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Bcontact.png)):** B keeps the shield higher above the mane and extends the blade forward above the reins; A dips the shield behind the crest and angles the foreshortened blade down across the horse's neck.
- **Follow, 242 ms ([Afollow.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Afollow.png) / [Bfollow.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Bfollow.png)):** Major B regression—blade disappears into the horse's withers/saddle behind a flat crossguard; A keeps the full blade visible, though grazing tightly across thigh and stirrup.
- **Recover, 542 ms ([Arecover.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Arecover.png) / [Brecover.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/bladeAB283a/Brecover.png)):** Both reset cleanly to idle, but B's blade abruptly reappears after vanishing at 242 ms, whereas A completes a continuous arc.
