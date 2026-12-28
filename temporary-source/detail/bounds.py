import json,itertools,pathlib,sys,collections
d=pathlib.Path('.tmp/detail')
def audit(path,size=(1440,900)):
 rows=json.loads(path.read_text())
 text=[r for r in rows if r[0]=='text' and r[2].strip()]
 errors=[]
 for _,(x,y),label,n,c,font,w in text:
  if x<0 or y-n<0 or x+w>size[0] or y>size[1]:errors.append(('outer',label))
 for a,b in itertools.combinations(text,2):
  (_, (x,y),s,n,_,_,w),(_, (u,v),t,m,_,_,q)=a,b
  if s==t:continue
  if min(x+w,u+q)-max(x,u)>-2 and min(y,v)-max(y-n*.75,v-m*.75)>0:errors.append(('overlap',s,t))
 return errors
if __name__=='__main__':
 for path in sorted(d.glob('*.json')):
  for e in audit(path)[:6]: print(path.stem,e)
