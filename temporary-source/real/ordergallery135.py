from pathlib import Path
s=Path('fall.html').read_text().replace('From impact to landing','March orders during combat').replace('Before · B','Before · A').replace('After · A','After · B').replace('crossview130','crossview135').replace('crossview129','crossview134').replace('fallcheck130','ordersreview135')
s=s[:s.index('<p>')]+'''<p>Follow the three selected soldiers as they cross the road. Compare the route line over the impact and the order status in the lower panel. The left image shows round 134 and the right shows round 135.</p>
'''+s[s.index('<div class="controls">'):]
s=s.replace('<button value="first">First person</button><button value="hero">Hero follow</button>','')
s=s.replace('Scores and test results</a>', 'Scores and test results</a> · <a href="falls.html">Three cameras</a>')
Path('orders135.html').write_text(s)
s=Path('falltest.cjs').read_text().replace('fall.html','orders135.html').replace("?'129':'130'", "?'134':'135'").replace('seen.size!==24','seen.size!==8')
Path("test135.cjs").write_text(s)
s=Path("through128.html").read_text().replace('<nav></nav><p>', '<nav></nav><p><a href="orders135.html">March orders during combat</a> · <a href="falls.html">Fall animation</a> · ')
Path('index.html').write_text(s)
