from pathlib import Path as P
s=P('field344.py').read_text().split("s=P('testEnd.cjs')")[0]
exec(s.replace("{344:'Diagonal spacing'","{345:'Downhill stance',344:'Diagonal spacing'").replace("right===341?341:left","[341,345].includes(right)?right:left"))
s=P('reportField.py').read_text().replace('344','345').replace('Flash trial</option>', 'Flash trial</option><option value="pass344">Diagonal spacing</option>')
P('reportField345.py').write_text(s)
s=P('verifyField.py').read_text().replace('end=344','end=345').replace('final344','final345').replace('[340,341,344]','[340,341,344,345]').replace('trial==341','trial in [341,345]').replace("'[341,344]'","'[341,344,345]'").replace('[338,341,344]','[338,341,344,345]')
P('verifyField345.py').write_text(s)
s=P('testField.cjs').read_text().replace("'brace',36","'brace',45").replace("'index',24","'index',32").replace('[338,341]','[338,341,344]')
P('testField345.cjs').write_text(s)
