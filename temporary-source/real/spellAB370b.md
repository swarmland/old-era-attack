# Spell impact review: Build A vs Build B (12 renders)

I could only find changes in the army command view. In first person and hero follow, the A and B images look the same to me in both the impact and the scar frames.

## First person: Tie
| | Impact marks | Realism |
|---|---|---|
| A | 6 | 5 |
| B | 6 | 5 |

**What I see:** Both builds have the same glowing orange chunks around the bodies, the same smoke wisp and the same dark ground patch. The scar frames both show the same dark smoke plume in the sky and the same red-brown burnt area under the bodies. The scorch spreads only a little way onto the grass. The edge between the scorch and the grass looks natural, but the mark is mostly hidden under bodies, so it's hard to read as a crater.

## Hero follow: Tie
| | Impact marks | Realism |
|---|---|---|
| A | 6 | 5 |
| B | 6 | 5 |

**What I see:** Both builds have the same orange ember flecks around the horse body and the same smoke puffs near the knights on the right. In the scar frames, the mist behind the trees and the dark patch around the bodies match. The scar is hard to read because the green-robed staff hero stands right on top of it. The bodies also look partly sunk into the scorch in both builds.

## Army command: B
| | Impact marks | Realism |
|---|---|---|
| A | 6 | 5 |
| B | 7 | 6 |

**Impact frame:**
- **A:** A dense spray of bright orange specks spreads over the grass. It's easy to spot, but it looks like noise or confetti more than burning ground.
- **B:** The orange is mostly replaced by darker red glowing edges and charred brown ground. It sits in the lit scene better.

**Scar frame:**
- **A:** A small, soft grey-black patch around the bodies, which fades fairly convincingly into the dirt road.
- **B:** A bigger, darker burn with streaks spreading outward, mostly to the right, so it's much clearer as a blast mark from RTS height. The bodies also look more burnt.

## The two changes I can see
1. **Army impact:** The bright orange ember specks are now darker red glowing edges with more charred ground.
2. **Army scar:** The burn mark is bigger and darker and now has outward streaks.

## Possible regressions in B
- **Spiky streaks:** The outward streaks in the B scar have sharp, regular edges and look stamped on. A's softer edge blended better.
- **Impact harder to spot:** The darker B impact stands out less against sunlit grass from RTS height. A's bright specks made it easier to see at a glance.
- I found no regressions in first person or hero follow. Those images look the same in A and B.

## Problems shared by both builds
- In the first-person scar frame, the smoke plume looks like a flat sprite.
- Bodies clip into the scorched ground.
- The hero model hides the scar in hero follow.
- No light from the impact falls on the soldiers or ground nearby.

**Overall:** B wins narrowly, and only in the army command view. The other two views tie.
