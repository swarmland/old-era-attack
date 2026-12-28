from pathlib import Path
import re,sys
n=int(sys.argv[1])
s=Path('verify211.py').read_text()
v=s[:s.index(' base=evidence')]+'''
 base=evidence(223)
 for trial in range(224,FINAL+1):
  assert base==evidence(trial),(prefix,trial)
  assert base.count('MARCH true')==3 if prefix=='ash' else sum(l.startswith('MARK ') for l in base)==9
  print(prefix,trial,'matching simulation inputs and times, nine pairs')
for trial in range(224,FINAL+1):
 for tag,rev in [('A',trial if trial%2 else 223),('B',223 if trial%2 else trial)]:
'''.replace('FINAL',str(n))
v+='\n'.join(' '+l for l in s[s.index(' for key,f,k in'):s.index('logs=')].replace('cinder211','cinder{trial}').splitlines())+'\n'
v+=s[s.index('logs='):s.index('for n in [207')].replace('17','18').replace('final211','final'+str(n))
v+=s[s.index('for n in [207'):s.index(" print(n,'eight broad")+len(" print(n,'eight broad images matched both reviews')")].replace('[207,211]',f'range(223,{n+1})')
Path('verifysoil.py').write_text(v)
