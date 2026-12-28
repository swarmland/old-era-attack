from pathlib import Path
base=Path('../..')
s=(base/'game.gd').read_text().replace('res://hud.gd','res://.tmp/lobbyfilm/hud.gd').replace('  var err = net.create_server','  if kind=="host": net.set_bind_ip("127.0.0.1")\n  var err = net.create_server').replace(' lobby.create(locked)',' lobby.create(locked)\n lobby.endpoint="127.0.0.1"').replace('DisplayServer.clipboard_set(text)','Engine.set_meta("demo_clip",text)')
Path('game.gd').write_text(s)
Path('hud.gd').write_text((base/'hud.gd').read_text().replace('DisplayServer.clipboard_get()','str(Engine.get_meta("demo_clip"))'))
