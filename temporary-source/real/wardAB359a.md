**Pairwise Review (A vs B)**

1. **First-person Approach** ([Afirstapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Afirstapproach.png) / [Bfirstapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Bfirstapproach.png)) — **B**
   - Contact: A 4/10, B 6/10 | Realism: A 5/10, B 5/10.
   - Clue: A tucks the shield close and angled broadside to the camera so the blade grazes the left rim. B extends the shield forward (clear torso gap) and squares it toward the attacker; blade meets front face cleanly at the spark. Both have stiff upright stances, minimal weight, flat starburst feedback, and identical lighting/environment.

2. **First-person Guard** ([Afirstguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Afirstguard.png) / [Bfirstguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Bfirstguard.png)) — **B**
   - Contact: A 4/10, B 5/10 | Realism: A 5/10, B 5/10.
   - Clue: Attacker lunges well in both, but defender stands rigidly straight-legged. A holds the shield low and sideways for rim contact; B raises, extends, and squares the shield so the blade meets its face, though the spark drops visibly below the blade tip near the wrist.

3. **Hero-follow Approach** ([Aheroapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Aheroapproach.png) / [Bheroapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Bheroapproach.png)) — **B**
   - Contact: A 4/10, B 6/10 | Realism: A 6/10, B 6/10.
   - Clue: Elevated angle confirms A's tucked sideways shield and rim hit versus B's extended, squared shield meeting the thrust cleanly at the spark. Stance, weight, VFX, and shaders match.

4. **Hero-follow Guard** ([Aheroguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Aheroguard.png) / [Bheroguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Bheroguard.png)) — **B**
   - Contact: A 4/10, B 5/10 | Realism: A 6/10, B 6/10.
   - Clue: B presents a forward, squared blocking plane meeting the lunging blade instead of A's sideways rim block, but repeats B's downward-shifted spark below the blade line.

5. **Army-command Approach** ([Aarmyapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Aarmyapproach.png) / [Barmyapproach.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Barmyapproach.png)) — **Tie**
   - Contact: **unknown** (readability A 4/10, B 4/10) | Realism: A 7/10, B 7/10.
   - Clue: Figures are too small to confirm blade-shield meet; the thin blade vanishes against dirt/shadow behind the oversized orange spark, and A/B look indistinguishable.

6. **Army-command Guard** ([Aarmyguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Aarmyguard.png) / [Barmyguard.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/wardAB359a/Barmyguard.png)) — **Tie**
   - Contact: **unknown** (readability A 4/10, B 4/10) | Realism: A 7/10, B 7/10.
   - Clue: Attacker's lunge silhouette and spark blob read at RTS scale, but exact contact and shield angle are too small to verify; A and B appear indistinguishable.

**Regressions (B vs A)**
- **Guard spark offset:** In both guard views, B's spark sits below the blade's hit point on the shield (aligned in A).
- **Stiff contrast:** B's straight extended arm accentuates the defender's rigid, unbraced torso and legs.

**Two Changes**
1. **Lock VFX to hit geometry:** Anchor sparks to the exact blade-shield intersection and replace the flat starburst with directional sparks, subtle surface flash, and brief shield recoil.
2. **Add grounded weight:** Give the defender bent knees, braced rear foot, and shoulder lean behind the shield, plus forward lunge commitment on approach thrusts.
