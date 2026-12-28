from pathlib import Path
s=Path("orders140.html").read_text().replace('selected value="141">All changes · 135 to 140','selected value="142">All changes · 135 to 142</option><option value="141">Before marker spacing · 135 to 140').replace('trials={141:',"trials={142:[135,142,'A'],141:")
Path("orders142.html").write_text(s)
s=Path("test140.cjs").read_text().replace('orders140.html','orders142.html').replace('n===141','n>=141').replace('Math.min(n,140)','(n===141?140:n)').replace('seen.size!==24','seen.size!==28')
Path('test142.cjs').write_text(s)
s=Path('index140.html').read_text().replace('orders140.html','orders142.html')
Path('index142.html').write_text(s)
