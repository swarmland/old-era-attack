from pathlib import Path
import sys
dest=sys.argv[1]
Path('.tmp/visual/'+dest).mkdir(exist_ok=True)
s=Path("render_review.gd").read_text().replace('.tmp/review','.tmp/visual/'+dest)
s=s.replace('func play():','func play():\n RenderingServer.render_loop_enabled=false')
lines=[l for l in s.splitlines() if '  await shot("' in l]
s=s[:s.index(' if "vanguard" in OS.get_cmdline_user_args():\n  await shot(')]+ ' g.graphics_notice=0\n'
for key in sys.argv[2:]:
 matched=[l for l in lines if 'shot("'+key+'"' in l]
 if matched:s+=matched[0][1:]+'\n'
 else:print('unknown',key)
s+=' g.queue_free()\n await process_frame\n quit(result)\n'
Path('.tmp/visual/'+dest+'.gd').write_text(s)
