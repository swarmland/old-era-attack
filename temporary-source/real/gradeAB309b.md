# Blind A/B review: crest (rest) and march

I looked at all twelve images in the image viewer and nothing else.

| Pair | Weight/contact A / B | Realism A / B | Visible clue | Pick |
|---|---|---|---|---|
| First-person, crest | 6 / 6 | 6 / 6 | Same pose, same unit and horse positions. Boots sit on the rock in both. B's foreground grass blades are a little taller and thicker. | Tie |
| Hero, crest | 6 / 6.5 | 6.5 / 6.5 | B's framing is clearly steeper and more overhead: less horizon, and the hill reads as a dome with a rocky rim. In B the shadows under the horses join the hooves more clearly, and the ring of units is easier to read from above. | B (slight, see note) |
| Army, crest | 6 / 6 | 6.5 / 6.5 | The unit grid on the rock is identical. B is shifted up a few pixels. The tiny horses look the right size next to the boulder pile in both. | Tie |
| First-person, march | 5.5 / 5.5 | 6 / 6 | Both have the same problem: the infantry on the ridge looks oversized and floaty against the sky, and the horse near the centre is partly hidden. B only differs in denser grass on the left. | Tie |
| Hero, march | 6 / 6 | 6.5 / 6.5 | Same column of horses with the same rear-view hindquarters and shadows. B's framing is about 20 px higher. | Tie |
| Army, march | 5.5 / 5.5 | 6.5 / 6.5 | The images look identical. Units are a cluster of orange and grey specks: overhead you can see a group but can't tell horses from infantry. | Tie |

**Regressions:** I found none in either build. The one thing to check is that B's hero crest camera doesn't match A's, even though they're supposed to be the same. That pair is partly a framing comparison, not purely a rendering one, so treat B's edge there with caution.

**Top two changes:**
1. **Ground contact on slopes (both builds).** On the first-person march ridge the infantry look too big and don't seem planted. Add contact shadows or ambient occlusion where feet meet the ground, and check how big units look on the skyline.
2. **Overhead readability of the army (both builds).** From the army camera, horses and infantry merge into specks. Give the cavalry a stronger outline or a distinct value contrast, and make the shadows under each unit clearer so their weight reads from above.

Overall, the two builds look essentially the same. B's only visible differences are slightly lusher foreground grass and the shifted hero crest camera.
