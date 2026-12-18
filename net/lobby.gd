extends RefCounted

# Ephemeral session password. Only the clipboard invite carries the key.
const PREFIX="old-era-attack://"
const LEGACY_PREFIX="crownfall://"
const BYTES=16
const DENIED=-6
var staging=false
var held_mask=0

var key=""
var endpoint=""
var addresses=[]
var feedback=""
var feedback_until=0.

func refresh_holds(seats,now):
 held_mask=0
 for id in seats.deadlines:
  if seats.deadlines[id]>now: held_mask|=1<<id

func held(id):
 return (held_mask & (1<<id))!=0

static func random_key():
 return Crypto.new().generate_random_bytes(BYTES).hex_encode()

static func valid_key(value:String):
 return value.length()==BYTES*2 and value.is_valid_hex_number(false) and value.hex_decode().hex_encode()==value

static func valid_host(value:String):
 if value.is_empty() or value.length()>253: return false
 if value.is_valid_ip_address(): return value not in ["0.0.0.0","::"]
 for part in value.split("."):
  if part.is_empty() or part.length()>63 or part.begins_with("-") or part.ends_with("-"): return false
  for c in part.to_lower():
   if not "abcdefghijklmnopqrstuvwxyz0123456789-".contains(c): return false
 return true

static func is_invite(text:String):
 var value=text.strip_edges()
 return value.begins_with(PREFIX) or value.begins_with(LEGACY_PREFIX)

func parse(text:String):
 var value=text.strip_edges()
 var password=""
 if is_invite(value):
  var fields=value.split("://",true,1)[1].split("#")
  if fields.size()!=2 or not valid_key(fields[1]): return false
  password=fields[1]
  value=fields[0]
 if not valid_host(value): return false
 endpoint=value
 key=password
 return true

func create(locked:bool):
 staging=true
 key=random_key() if locked else ""
 addresses.clear()
 for ip in IP.get_local_addresses():
  if ":" in ip or ip.begins_with("127.") or ip.begins_with("169.254.") or not valid_host(ip): continue
  if ip not in addresses: addresses.append(ip)
 addresses.append("127.0.0.1")
 endpoint=addresses[0]

func invite():
 if not valid_host(endpoint): return ""
 return endpoint if key.is_empty() else PREFIX+endpoint+"#"+key

func proof(nonce:String,slot:int,choice:int):
 if key.is_empty() or not valid_key(nonce): return ""
 # Keep the original challenge format for existing hosts.
 var data=("Crownfall/%s/%d/%d"%[nonce,slot,choice]).to_utf8_buffer()
 return Crypto.new().hmac_digest(HashingContext.HASH_SHA256,key.hex_decode(),data).hex_encode()

func accepts(nonce:String,slot:int,choice:int,response:String):
 if key.is_empty(): return response.is_empty()
 if response.length()!=64 or not valid_key(nonce): return false
 return Crypto.new().constant_time_compare(proof(nonce,slot,choice).to_utf8_buffer(),response.to_utf8_buffer())
