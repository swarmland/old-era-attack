extends SceneTree
const Lobby=preload("res://lobby.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 var host=Lobby.new()
 var guest=Lobby.new()
 host.create(true)
 host.endpoint="192.168.1.42"
 var invite=host.invite()
 check(invite.begins_with("old-era-attack://192.168.1.42#") and host.key.length()==32,"Private invite carries an address and random password")
 check(guest.parse("  "+invite+"\n") and guest.endpoint==host.endpoint,"Pasted invite tolerates surrounding whitespace")
 var legacy=invite.replace(Lobby.PREFIX,"crownfall://")
 check(Lobby.is_invite(invite) and Lobby.is_invite(legacy) and guest.parse(legacy) and guest.key==host.key,"Both invite formats are masked and accepted")
 var nonce=Lobby.random_key()
 var proof=guest.proof(nonce,3,1)
 check(host.accepts(nonce,3,1,proof) and proof!=host.key,"Password proof admits a valid invite")
 check(not host.accepts(Lobby.random_key(),3,1,proof),"New challenge invalidates captured proof")
 check(not host.accepts(nonce,2,1,proof) and not host.accepts(nonce,3,0,proof),"Proof binds team, role and lineage")
 check(not host.accepts(nonce,3,1,""),"Direct connection cannot bypass invite")
 host.create(true)
 check(not host.accepts(nonce,3,1,proof),"New lobby invalidates old invite")
 for value in ["","old-era-attack://example.com","old-era-attack://#"+guest.key,invite+"#extra","old-era-attack://127.0.0.1#bad","https://example.com","0.0.0.0","bad address"]:
  check(not guest.parse(value),"Malformed join rejected")
 host.create(false)
 host.endpoint="friends.example.org"
 check(guest.parse(host.invite()) and guest.key=="" and host.accepts(nonce,1,1,""),"Open hosts retain direct hostname support")
 check(guest.parse("::1") and guest.parse("127.0.0.1"),"Both IP families accepted")
 quit(int(failures>0))
