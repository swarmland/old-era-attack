# Blind A/B review: slope formations

I looked at all 12 images and found almost no difference between A and B. Troop placement, terrain, shadows and lighting match in every pair. The changes I can see are small: shield and arm poses, and in one pair, grass.

| Pair | Weight/contact A / B | Realism A / B | Visible clue | Pick |
|---|---|---|---|---|
| firstcrest | 5 / 5 | 6 / 6 | B's foreground grass is taller and denser, which could be normal vegetation variation. The rightmost soldier's boots meet the rock the same way in both. | Tie |
| herocrest | 6 / 6 | 6 / 6.5 | B's front-row foot soldiers show white-cross tabards and shields held forward, which reads as more detailed. Horse stance and hoof shadows match. | Tie (B slightly better on realism) |
| armycrest | 5 / 5 | 6 / 6 | The formation grid reads the same overhead in both. Horses are only a few pixels tall, so ground contact can't be judged at this zoom. | Tie |
| herobank | 6 / 6 | 6 / 6 | The orange horse in front has all four hooves planted and casting shadows in both. Its outline shifts very slightly in B. | Tie |
| firstmarch | 5 / 5 | 6 / 6 | The soldier silhouetted on the crest stands right on the ridgeline in both, with no visible float. B's left-foreground shield sits lower. | Tie |
| heromarch | 5.5 / 5.5 | 6 / 6 | Horse hindquarters and tail angles match. In both, the raised hooves near the rocks look the same. | Tie |

## Regression
Neither build shows a clear regression.

## Problems in both builds
- **Horses on slopes:** In firstcrest the cavalry on the crest stand level, with no lean or weight shift toward the uphill side, and grass hides their hooves. That makes ground contact impossible to judge.
- **Overhead view (armycrest):** Riders and horses blend into dark blobs against the grey rock. Footmen and cavalry are hard to tell apart from above.

## Top two changes to make
1. **Make horses react to the slope:** Tilt the body to follow the slope and shorten the legs on the uphill side so the hooves visibly plant. Add small contact shadows at each hoof so contact still reads where grass covers the feet.
2. **Make units easier to read from above:** Give each unit a brighter top colour or banner and a soft dark ground shadow so it stands out from the rock at the army camera's distance.
