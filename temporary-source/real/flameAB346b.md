# Blind A/B review: spell impact and scar

Each A/B pair uses the same camera, units, HUD and timing. The scar frames look almost identical. The hit frames differ slightly, and only in the fire sprite.

## First person

**Hit**
- **A:** impact 6, realism 5. The fireball is wide and spreads left past the horse's foreleg. It has a darker, smoky core and greenish-brown blotches inside, so it reads as a flat textured card in front of the horse.
- **B:** impact 6, realism 5.5. The fireball is a little tighter and more evenly orange, with fewer muddy blotches. Its glow and size are about the same as A's.
- **Pick:** B, by a small margin.

**Scar**
- **A:** marks 7, realism 6. There's a dark scorch disc with scattered debris and ember chunks, a heap of bodies and horse, plus a black smoke plume in the sky. The scorch blends softly into the dirt path, but bodies lying in a clean pile look staged.
- **B:** marks 7, realism 6. Same scorch, debris and plume, and I couldn't see a difference.
- **Pick:** tie.

## Hero follow

**Hit**
- **A:** impact 6.5, realism 5. A warm glow lights the grass under the horse, but the flames include camouflage-like green and dark patches. Fire from the horse's belly down to the ground looks like one billboard and covers the legs.
- **B:** impact 6.5, realism 5.5. The flame colour is cleaner and the hot base near the embers is slightly brighter. It's still a billboard.
- **Pick:** B, slightly.

**Scar**
- **A:** marks 7, realism 6.5. A dark scorched patch sits under the bodies, with grey smoke wisps on the right and broken earth clods. The soft contact shading grounds it well against the sunlit grass.
- **B:** marks 7, realism 6.5. Same as A. Any difference in the smoke wisps is too small to call.
- **Pick:** tie.

## Army command

**Hit**
- **A:** impact 6, realism 5. The blaze is small (about 50 px) with a warm halo on the path. The damage numbers (−113, −75, −80) do most of the work. The blaze is half hidden behind unit markers and health bars.
- **B:** impact 6, realism 5. The fire looks a bit more compact and the halo slightly smaller. That's hard to confirm at this size.
- **Pick:** tie.

**Scar**
- **A:** marks 7.5, realism 6.5. There's a clear dark burn blot with bodies and scattered debris on the dirt track. It's very readable from above and sits naturally under the tree shadows.
- **B:** marks 7.5, realism 6.5. No visible difference.
- **Pick:** tie.

## Overall
Overall, B is slightly better on the hit frames and the scars are a tie. The gap is small, and I may not be able to tell real changes from frame noise.

## Two changes I can see (A → B)
1. The fireball is cleaner and more evenly orange, with less of the muddy green and dark mottling (clearest in the hero-follow hit).
2. The flame area is a bit tighter around the impact point (first-person hit, and maybe the army hit).

## Regressions
- **A → B:** none visible. The scars, lighting, plume and HUD all match.
- **Still in both builds:**
  - The flame is a flat card that covers the horse's legs, with no light cast onto the rider or nearby soldiers.
  - The army-view hit is too small and hidden behind unit markers.
  - The scar has no fresh glowing embers or heat shimmer.
  - The bodies sit in a neat pile and look staged.
