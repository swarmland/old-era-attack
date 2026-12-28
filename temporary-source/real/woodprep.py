from pathlib import Path as P
import re,sys
end=int(sys.argv[1])
for name,source,options,count in [('wood','leaves',list(range(272,end+1)),6),('stances','bank',[270],9)]:
 s=P(source+'.html').read_text()
 s=re.sub('<option .*?</select>',''.join(f'<option value="{v}">Trial {v}</option>' for v in options[::-1])+'</select>',s)
 s=re.sub(' const (?:left=262|\\[left,right,a\\]).*',' const left=269,right=Number(n),a=right%2?right:left;',s)
 s=re.sub(" const prefix=.*"," const prefix='grade';",s)
 s=re.sub(" if\\(n==='220'.*","",s).replace('leafAB','woodAB').replace("Broadleaf trees","Woodland comparison").replace('Hillside formations','Hillside stance')
 P(name+'.html').write_text(s)
 test=P('testleaves.cjs').read_text().replace('leaves.html',name+'.html').replace('[220, 221, 222, 223]',str(options)).replace('!==36','!=='+str(count*(1+len(options))))
 P('test'+name+'.cjs').write_text(test)
s=P('reportbank.py').read_text().replace('262','269').replace('258','262').replace('[Spell impact]', '[Woodland](wood.html) · [Hillside stance](stances.html)').replace('[Hillside formations](bank.html) · ','').replace('Before formation changes','Before woodland changes').replace('[263, 264, 266, 267, 268]','[]').replace('href="strike.html">Spell impact','href="wood.html">Woodland').replace('href="bank.html">Hillside formations</a> · <a ','').replace("if(key==='battle')","if(key==='first')").replace("if(key==='orders')","if(key==='battle')").replace("Open Hillside formations for the bank and march from all three cameras.","Open Woodland for trees from all three cameras.").replace("Open Fire damage for three viewpoints and a simulated attack.","Open Hillside formations for the bank and march from all three cameras.")
s=s.replace("replace('[Woodland](wood.html) · [Hillside stance](stances.html)', '[Woodland](wood.html) · [Hillside stance](stances.html)')","replace('[Hillside formations]', '[Woodland](wood.html) · [Hillside stance](stances.html) · [Hillside formations]')").replace("""replace('href="wood.html">Woodland','href="wood.html">Woodland')""","""replace('href="bank.html">Hillside formations','href="wood.html">Woodland</a> · <a href="stances.html">Hillside stance</a> · <a href="bank.html">Hillside formations')""")
P('reportwood.py').write_text(s)
P('scorewood.py').write_text(P('score269.py').read_text().replace('269',str(end)).replace('Hillside formations](bank.html)','Woodland](wood.html)').replace('#formation-motion-and-sound','#woodland-checks'))
