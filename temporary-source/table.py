from matrix import *
def builds(n):
 mixed=read('tune'+n)
 controls=read('ctrl'+n)+read('heroes'+n)
 assert len(controls)==120 and len(mixed)==48
 return mixed,controls
def rounding(d):
 l=[sum(x['winner']==j for x in d) for j in range(2)]
 return f"{l[0]} / {l[1]} | {sum(x['first']==x['winner'] for x in d)}/{len(d)} | {statistics.median(x['seconds'] for x in d):g} s"
a,b=builds("10")
c,d=builds(sys.argv[1])
print("| Role | Race | Control before | Control after | Mixed before | Mixed after |")
print("| --- | --- | ---: | ---: | ---: | ---: |")
for i,role in enumerate(['Warrior','Shooter','Wizard','King']):
 for r,race in enumerate(['Human','Elf','Dwarf','Orc'][:4 if i%2==0 else 3]):
  print('| '+ ' | '.join([role,race]+[appearances([x for x in data if x['west'][i]!=x['east'][i]],i,r) for data in (b,d)]+[appearances(data,i,r) for data in (a,c)])+' |')
print("\n| Games | Tide / Ember | Wins avoiding first death | Median duration |\n| --- | ---: | ---: | ---: |")
for name,games in [('Mixed before',a),('Mixed after',c),('Control before',b),('Control after',d),('All before',a+b),('All after',c+d)]:
 print('| '+name+' | '+rounding(games)+' |')
