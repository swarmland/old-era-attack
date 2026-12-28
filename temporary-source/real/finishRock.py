from pathlib import Path as P
import sys
n=int(sys.argv[1])
assert n in [328,329]
trial=329 if n==328 else 328
s=P('rock.html').read_text().replace('<option value="'+str(n)+'">','<option selected value="'+str(n)+'">')
P('rock.html').write_text(s)
s=P('notes328.md').read_text().replace('327 was a diagnostic run','''| 329, A | Recessed softer material around the base and blended grass using height. | [Gemini](rockAB329a.md) · [Claude](rockAB329b.md) | [Gemini](p329a.md) · [Claude](p329b.md) |

### Direct comparison

[Inspection slider](rock.html?trial=edge) · [Gemini](edgeAB329a.md) · [Claude](edgeAB329b.md) · [Height benchmark](toeCost.log)

'''+P('edgeDecision.md').read_text()+'''

327 was a diagnostic run''').replace('All comparisons use 324 as the baseline.', 'The four rows above use 324 as the baseline. The extra comparison uses 328 as A and 329 as B.').replace(' |\n\n| 329',' |\n| 329')
if n==329:
 a,b=s.split('## Timing and sound')
 s=a+'## Timing and sound'+b.replace('328','329').replace('4.02','3.86').replace('14.87','14.37')
P('rockNotes.md').write_text(s)
s=P('reportRock.py').read_text().replace('328',str(n)).replace('Verge trial</option>',f'Verge trial</option><option value="pass{trial}">'+('Eroded slopes' if trial==329 else 'Height-aware shadows')+'</option>')
s=s.replace("a=a.replace('Open Summit geology for the same slope from all three cameras.',", "a=a.replace('Open Woodland for trees from all three cameras.',")
P('writeRock.py').write_text(s)
s=P('verify329.py').read_text().replace('end=329','end='+str(n)).replace('final329/','final'+str(n)+'/').replace('325,326,328,end','325,326,328,329')
P('verifyChosen.py').write_text(s)
s=P('test329.cjs').read_text().replace('324,325,326,328',f'324,325,326,{trial}')
P('testChosen.cjs').write_text(s)
