from captions import enhance
from pathlib import Path
import re,base64
html=Path('../ultracut/player.html').read_text().replace('Ultra gameplay trailer','Gameplay demo').replace('Ultra','King-Demo').replace('one-minute gameplay trailer','gameplay demo narrated by Nico').replace('1.379','1.778').replace('1920/1392','16/9').replace('??61','??75')
html=re.sub(r'const chapters=.*',"""const chapters=[[0,'Three roles'],[15,'Castle raid'],[23,'4v4'],[26,'Home islands'],[37,'Expansion'],[49,'Eldergold'],[58,'Oases'],[69,'Team fight']]""",html)
html=html.replace("'0:'+String(t)","Math.floor(t/60)+':'+String(t%60)")
html=html.replace('ENCODED_VIDEO',base64.b64encode(Path('share.mp4').read_bytes()).decode())
Path('../../recordings/promo/Old-Era-Attack-King-Demo.html').write_text(enhance(html))
check=Path('../ultracut/check.cjs').read_text().replace('Ultra','King-Demo').replace('results[0]-60','results[0]-74.2').replace('0,9,18,25,34,40,46,55','0,15,23,26,37,49,58,69')
Path('check.cjs').write_text(check)
