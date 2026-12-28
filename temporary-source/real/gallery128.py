from pathlib import Path
p=Path('summit.html')
s=p.read_text().replace('<option selected value="127">','<option selected value="128">128 · Soil and grass</option><option value="127">').replace("base=n==='127'?", "base=n==='128'?'127':n==='127'?").replace("'112','125']","'112','125','128']").replace('const notes={','const notes={128:"Compare the soil at the base and the warmer patches in the hollows. The projection and the profile are unchanged.",')
p.write_text(s)
s=Path('check127.cjs').read_text().replace('seen.size!==39||','seen.size!==42||')
Path('check128.cjs').write_text(s)
s=Path('verify127.py').read_text().replace("('grades127','gradecheck127',6)","('grades127','gradecheck127',6),('grades128','gradecheck128',6)").replace("('grade126','grade127'","('grade128','grade126','grade127'").replace('(127,111,127)]','(127,111,127),(128,128,127)]')
Path('verify128.py').write_text(s)
