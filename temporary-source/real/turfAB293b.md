# Fire spell impact check: A vs B

Ground-impact verdict only. HUD, poses and camera framing were not scored. Bodies cover the centre of the impact in every view.

**First person: B wins (A 5/10, B 6.5/10)**
- **At 1.25 s:** A shows large flat orange patches that look like lava on and around the bodies, with very little loose material. B's embers sit on discrete chunks, and it adds clods on the dirt (around x330 and x730) and a small dark hole out on the path (around x518, y488).
- **At 3.2 s:** A is left with a flat dark decal and two or three chunks. B keeps more scattered clods with contact shadows, so the debris looks thrown out of the ground. In both, the scar is a darkened ring with no visible bowl or raised rim.

**Hero-follow: B wins (A 5/10, B 6.5/10)**
- **At 1.25 s:** A's ember sheet (around x760, y455) looks painted on. B breaks it into glowing pieces and adds small pits on the dirt (around x715, x820 and x945, at y≈510).
- **At 3.2 s:** B's clods and pits remain and look grounded. One regression: the block on the grass at about x435, y437 is angular, looks like a brick, and is too big for turf debris. It reads as a prop, not soil. I can't tell whether it is floating.

**Overhead: B by a narrow margin (A 5/10, B 5.5/10)**
- **At 1.25 s:** both show a blackened blob with orange sparks, and they look almost the same.
- **At 3.2 s:** A is a soft smudge with no debris. B adds dark specks, but they form an evenly spaced ring at about the same distance from the centre, like a polka-dot stamp. That pattern looks artificial from this height.

**Common to both builds:** neither one shows real crater depth. The scar stays flat, the grass right at the rim isn't flattened, singed or thrown back, and no grass clumps are kicked up.

**Top two fixes**
1. **Give the scar some depth.** Add a shallow dip or parallax-darkened bowl with a raised, lighter rim of churned soil. Burn the grass on a gradient (bent and blackened stalks at the edge) rather than stopping it at a hard decal edge.
2. **Make the debris less regular.** Vary distance and size, cluster pieces in the throw direction, and include grass and turf clumps rather than just stones. Keep chips small (no brick-sized blocks) and fade their glow as they cool.
