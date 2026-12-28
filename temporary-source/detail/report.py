import itertools,pathlib,json,collections
summary=collections.Counter()
seen={}
for row in open('.tmp/detail/survey.jsonl'):
 tag,(W,H),texts=json.loads(row)
 for _,(x,y),s,n,c,f,w in texts:
  if x<-1 or y-n<-1 or x+w>W+1 or y>H+1:
   key=(tag.split('_')[0],'outer',s)
   summary[key]+=1;seen[key]=[tag,W,H,x,y,w]
 for a,b in itertools.combinations(texts,2):
  (_, (x,y),s,n,_,_,w),(_, (u,v),t,m,_,_,q)=a,b
  if s==t:continue
  if min(x+w,u+q)-max(x,u)>-2 and min(y,v)-max(y-n*.75,v-m*.75)>0:
   key=(tag.split('_')[0],s,t)
   summary[key]+=1;seen[key]=[tag,W,H,x,y,w,u,v,q]
for k,v in summary.most_common(100):print(v,k,seen[k])
