**Scores (Weight/Contact / Realism, 1–10)**

1. **firstcrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Afirstcrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Bfirstcrest.png)) — **Tie** | A 5/6, B 5/6  
   No visible difference. Mid-slope infantry lean onto rock well, but upper-left boots sit lightly on grass and crest horses look rigidly perched; sparse grass tufts and a glossy pistol soften realism.

2. **herocrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Aherocrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Bherocrest.png)) — **Tie** | A 4/6, B 4/6  
   No visible difference. Left-slope tan and grey horses pitch uphill as rigid bodies rather than articulating legs; right-slope infantry stand upright with flat boots grazing angled rock. Unit-to-tree scale feels believable.

3. **armycrest** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Aarmycrest.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Barmycrest.png)) — **Tie** | A 6/7, B 6/7  
   No visible difference. Best terrain realism (stone road, ruts, mound shading) and grounding cast shadows. Overhead formation and hero legibility are clear, though dark-blue armor blends slightly into grey rock.

4. **herobank** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Aherobank.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Bherobank.png)) — **Tie** | A 5/6, B 5/6  
   No visible difference. Terrain and scale read well, but foreground hooves and left-flank boots show soft, detached shadow blobs alongside cloned shield-up infantry poses.

5. **firstmarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Afirstmarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Bfirstmarch.png)) — **Tie** | A 4/6, B 4/6  
   Only visible difference: riders on the grey and reddish horses hold shields slightly more edge-on in B, with no grounding change. The rightmost soldier's flat boots skim the rounded crest against the sky with weak contact occlusion.

6. **heromarch** ([A](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Aheromarch.png)/[B](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/slopeAB283a/Bheromarch.png)) — **Tie** | A 5/6, B 5/6  
   No visible difference. Dirt-to-rock terrain convinces, yet the foreground chestnut horse's white hind hoof and bottom-right infantry boots lack crisp contact darkening, and the hero crowds the chestnut flank.

**Regressions:** None visible in either build (all ties; only a minor rider-shield angle shift in `firstmarch`).

**Top Two Changes:**
1. **Slope-aware limb IK and contact occlusion:** Articulate horse legs to keep torsos more level on steep slopes (`herocrest`), conform soles to hill crests (`firstmarch`), and tighten hoof/boot contact shadows.
2. **Pose variation and overhead contrast:** Break up synchronized shield stances (`herobank`, `firstmarch`) and lift blue-armor value contrast against rocky grey terrain (`armycrest`).
