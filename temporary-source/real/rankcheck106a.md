**Scores (Realism/Readability/Grounding, /10)**
- [Afirst.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Afirst.png): **7/6/6.5** — Far-left soldier stands isolated in grass (hiding left rock pile); dark and chestnut horses are heavily occluded behind infantry.
- [Bfirst.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Bfirst.png): **7/7.5/6.5** — Left rock pile shows; tighter stagger frames three horses cleanly between soldiers, though the rightmost soldier still blocks the chestnut horse.
- [Ahero.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Ahero.png): **7/7/7** — Open cobblestone separates the staff-holding mage from infantry, but dark, buckskin, and grey horses stack into a tangled rear silhouette.
- [Bhero.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Bhero.png): **7/6/6.5** — Dark horse separates left of the buckskin rider, but the nearest soldier overlaps directly behind the mage’s hood and the chestnut tail crowds the grey horse.
- [Aarmy.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Aarmy.png): **7/8/7** — All cyan selection rings stay separated with clear mage clearance, though cavalry spacing looks ragged (grey recessed, chestnut pushed forward).
- [Barmy.png](file:///Users/nicco/Documents/ChatGPT/pewpew/.tmp/real/rankcheck106a/Barmy.png): **7/6.5/6.5** — Crisp alternating zig-zag cadence, but the bottom soldier collides with the mage’s health bar/icon and middle horses nearly graze.

**Comparison & Flags**
- **First-person:** **B** reads better via cleaner horse-infantry interleaving; **A** leaves an awkward left gap with worse occlusion. Both show unnatural cloned stances and identical "XX" tabards.
- **Hero follow:** **A** protects hero separation despite rear cavalry stacking; **B** unstacks the dark horse but clips a soldier behind the mage.
- **Overhead:** **A** preserves clean ring separation; **B** looks more regimented but over-compresses onto the mage and packs cavalry tightly.

**Two Highest-Impact Suggestions**
1. **Enforce hero clearance and pair offset:** Keep **B**’s regular stagger while buffering around heroes and offsetting the rightmost horse/soldier to fix mage-UI overlap and first-person occlusion.
2. **Break pose cloning and deepen grounding:** Randomize idle stances, head turns, and subtle jitter, and darken contact shadows under boots and hooves.
