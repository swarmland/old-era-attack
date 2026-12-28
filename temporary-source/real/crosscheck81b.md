**Art review of the nine frames (scored only on what is visible)**

**First-person: 4.8/10**
| Criterion | Score |
|---|---|
| Realism | 5 |
| Grounding | 5 |
| Hit reactions | 3 |
| Impact persistence | 7 |
| Visible steps | 4 |

- **0.55 s:** A fireball is in the air above the hooded wizard. A blue ring on the grass marks the target area around the shield line.
- **0.75 s:** Flames reach the legs of the rider with the orange shield. The soldiers are still walking upright, with no visible flinch.
- **2.45 s:** Dark bodies lie in a scorched crater with two smoke columns. There are brown scorch flecks on the nearby grass. The wizard has left the frame.
- **Notes:** The cartoon-like gun and the king, who doesn't move in any frame, hurt the realism. The distant soldiers have weak contact shadows.

**Hero-follow: 6.8/10**
| Criterion | Score |
|---|---|
| Realism | 6 |
| Grounding | 6 |
| Hit reactions | 7 |
| Impact persistence | 8 |
| Visible steps | 7 |

- **0.55 s:** The fireball is falling over the mounted rider inside the ring. The hooded gunner on the left stands still, aiming.
- **0.75 s:** Fire bursts under the horse, which is rearing. The shield soldiers twist away. The gunner is clearly mid-stride, with one leg lifted behind.
- **2.45 s:** The horse and riders lie on a charred, ember-speckled patch with thin smoke. A shield soldier on the left looks like he is hovering in a crouch, with dark footprint marks under him.
- **Notes:** This is the strongest view. The long tree shadows ground the scene well, but the floating soldier undercuts it.

**Overhead: 5.3/10 (steps not scored)**
| Criterion | Score |
|---|---|
| Realism | 5 |
| Grounding | 6 |
| Hit reactions | 3 |
| Impact persistence | 7 |
| Visible steps | Unknown |

- **0.55 s:** A small orange flash sits inside the ring next to red enemy health bars. A dashed path leads to the move marker.
- **0.75 s:** There is a fire burst at the centre and the red bars disappear. The gunner fires a yellow tracer.
- **2.45 s:** A scorched crater with debris remains. The three soldiers have reached the marker, and the timer reads 00:02.
- **Notes:** The units are too small to judge their gait. The HUD covers a lot of the screen but is clear.

**Two most important next improvements**

1. **Readable hit reactions at about 0.75 s, at every camera distance.** Add a stagger or knockback before the ragdoll and a short hit flash. Also add a topple silhouette that can be read from overhead, which currently shows only a fire puff. In first-person, the burning soldiers keep marching.
2. **Contact grounding and locomotion.** Add foot IK and contact shadows on distant actors, and fix the hovering soldier in the hero-follow clash. Tie footprint decals to real foot plants, and give idle actors such as the king some subtle motion. In overhead, make the units slightly larger or add selection-scale animation so steps can be seen.
