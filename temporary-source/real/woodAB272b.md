# Forest vegetation review: build A vs build B

I looked at all 12 images. Overall it's very close. **B** has fuller, more natural crown shapes. **A** has cleaner leaves and you can see its branches better.

| Pair | A | B | Pick | Visible cue |
|---|---|---|---|---|
| firstlane | 5 | 6 | **B** | The two central trees form one connected canopy instead of separate clumps with sky showing through. |
| firstwood | 6 | 5 | **A** | B's leaves look stretched and streaky, like ribbons, especially at the top left. A's leaf clusters read as separate shapes and the tips catch the light. |
| herolane | 6 | 5 | **A** | B's yellow-green tips look plastic. B's right-hand crown hangs low and hides its trunk and the second trunk behind it, so the canopy looks like it's floating. |
| herowood | 6 | 6 | tie | B's crowns are fuller. A shows more branch structure below the canopy. |
| armylane | 5 | 6 | **B** | B's crowns have more depth and darker interiors. However, the bottom cluster now spreads further over the stone road. |
| armywood | 5 | 6 | **B** | The top trio reads as one mass with darker interior shading, not three separate puffballs. |

**Possible regression in B:** the ground shadows look almost identical to A's, even though B's canopies are larger. The shadows may not be updating to match the new canopy size. That's an inference from comparing the images, so worth checking.

**Repetition:** The same tree model shows up in groups of three, with the same root flares. In top-down views every crown has the same star-shaped branch pattern, which gives the tiling away.

**Gameplay obstructions:**
- armylane B: the bottom canopy covers more of the road and the wall.
- herowood (both builds): dark leaves sit right next to the knight on the right, which hurts how clearly that unit reads.
- firstwood: the canopy fills the top two-thirds of the first-person view. That's acceptable inside a forest, but foliage at eye level would block aiming.

**Two most effective changes:**
1. **Fix the leaves and inner shading.** Use leaf-cluster textures that aren't stretched and give them varied normals. Add self-shadowing or ambient occlusion that darkens the inside of each crown. This keeps B's fuller shapes and fixes the streaking.
2. **Add variety and fix shadows.** Randomize each tree's rotation, scale, crown tilt and colour so the star pattern and the groups of three stop repeating. Make sure the shadow shapes match the canopy you can see. Pull canopies back where they overhang lanes.
