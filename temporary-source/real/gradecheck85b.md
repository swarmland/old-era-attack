**Overall:** The A and B captures are almost the same in every view. I could only see a real difference in the overhead view.

**Eye level (Afirst vs Bfirst): tie**
- **Afirst:** The big rock bulge in the middle has smeared, stretched texture streaks running down its lower-left side. The front-right soldier stands straight up on a steep slope, and there's no contact shadow under his boots.
- **Bfirst:** It has the same streaks and the same stiff soldiers. That soldier's feet sit a few pixels higher, but neither version looks better for it. The sparse grass blades poke straight up out of bare stone, which looks artificial.

**Third person (Ahero vs Bhero): tie**
- **Ahero:** The horses and riders cast believable sun shadows on the hilltop. The hill's edge still meets the grass with a hard, light tan border.
- **Bhero:** It looks the same. The grey slabs near the bottom read as flat decals, not rock with real depth.

**Overhead (Aarmy vs Barmy): A is slightly better**
- **Aarmy:** The boulders around the hill are distinct and each casts its own small shadow, so the hill reads as a real pile of rubble.
- **Barmy:** The same rocks look softer and blend into the hill, more like a smeared texture. Both versions show a dark, dotted circle around the hill's base, which gives away that the hill was placed rather than grown from the ground.

**Scores (scene realism / terrain material / character grounding)**

| View | A | B |
|---|---|---|
| Eye level | 5 / 4 / 4 | 5 / 4 / 4 |
| Third person | 6 / 5 / 5 | 6 / 5 / 5 |
| Overhead | 6 / 6 / unknown | 6 / 5 / unknown |

The troops are too small overhead to judge how they touch the ground.

**Why neither looks like a photo:** The texture is stretched on steep faces, the ground changes in hard lines (stone straight to lawn), and the characters don't sit naturally on the slope.

**Two most important improvements**
1. **Fix how the hill's surface texture is applied and how it blends into the field.** Use triplanar mapping so steep faces don't stretch, with high-resolution rock and soil textures that have depth (normal and ambient-occlusion maps). Replace the hard circular edge and dotted outline with a gradual skirt of soil, loose stones and spreading grass.
2. **Plant the characters on the slope.** Make feet and hooves follow the slope angle, add contact shadows and darkening under each boot and hoof, and let them sink slightly into soil or grass. Right now they look like figures stood on top of a mesh.
