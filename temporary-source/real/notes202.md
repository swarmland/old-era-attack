## Infantry on slopes

[Four close-ups](boots.html) · [Three gameplay cameras](bootviews.html) · [Verification](verified202.log)

The visual pose now spreads the feet, flexes the knees, lowers the hips and shifts weight toward the leading foot on steep ground. It leaves simulation positions alone. Boot pitch considers the toe and heel under load. A change to contact shading keeps the downhill boots from turning black.

| Trial | Comparison | Independent findings |
|---|---|---|
| 197 | A revised, B original | [Gemini](bootcheck197a.md) and [Claude](bootcheck197b.md) gave the new stance 7 against 6 for grounding. The side view cut off a foot. |
| 198 | A original, B revised with more sole samples | [Gemini](bootcheck198a.md) gave grounding 8 against 5 and [Claude](bootcheck198b.md) gave 7 against 5. Both preferred B on all slopes and tied level ground. Both tied the gameplay views [Gemini](gcheck198a.md) and [Claude](gcheck198b.md). |
| 199 | A adjusted boot pitch, B previous | [Gemini](bootcheck199a.md) preferred B downhill and [Claude](bootcheck199b.md) saw little difference. Retained the pitch change for the measured improvement below. |
| 201 | A original, B revised, two hill positions | [Gemini](gcheck201a.md) preferred B in first person and hero follow, with a tie overhead. [Claude](gcheck201b.md) tied all three. See the separate eight-scene reads from [Gemini](p201a.md) and [Claude](p201b.md). |
| 202 | A previous pitch, B revised contact shadow | [Gemini](bootcheck202a.md) preferred B downhill for visible leather. [Claude](bootcheck202b.md) tied all four. Both still saw stiff torsos. |

### Measurements

The [dense sweep](bootgrid197.log) exposed four misses beyond 5 cm. [Vertex inspection](bootedge197.log) informed the expanded sampling. The [final sweep](bootends201.log) checked 144 headings, nine radii, two classes, both leading feet and both boots. Across 10,368 placements the lowest skinned point ranged from 4.38 cm below to 4.08 cm above ground.

That metric can miss an overhanging heel. For the less supported end, the median estimated gap dropped from 2.4–2.6 cm [before](bootends198.log) to 1.54–1.58 cm [after](bootends199.log), and the 90th percentile from 6.28–6.54 to 4.67–4.83 cm. The worst ledge gap remained 17.08 cm even with a [wider search](bootends200.log), so that extra work was discarded.

Reusing the stationary lower-body pose while the upper body animates reduced median time for 16 units from [0.385 ms](idleboots199.log) to [0.051 ms](idleboots201.log) in one headless benchmark. The sweep results matched. This measures pose fitting only.

The 17 headless suites passed 2,913 checks including 16 new motion checks. The [movement replay](transitions202.log) found zero stationary hoof drift in each view. [Footfall events](contacts142202.log) stopped during stagger and resumed afterward. The 73 sound checks and earlier audio samples cannot establish a current independent 8/10 for listening quality.
