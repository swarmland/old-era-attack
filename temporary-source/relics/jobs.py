import getpass, urllib.request as http, urllib.error as err, urllib.parse as url, json, base64,time
from pathlib import Path
root=Path('.tmp/relics')
endpoint='https://api.meshy.ai/openapi/v1/image-to-3d'
key=getpass.getpass('Meshy token: ')
class NoRedirect(http.HTTPRedirectHandler):
 def redirect_request(self,*args): return None
client=http.build_opener(NoRedirect)
def api(task='',body=None):
 req=http.Request(endpoint+task,json.dumps(body).encode() if body else None,{'Authorization':'Bearer '+key,'Content-Type':'application/json'})
 try:
  with client.open(req,timeout=100) as f:return json.load(f)
 except err.HTTPError as e:
  print('API',e.code,e.read().decode().replace(key,'[redacted]')[:180]);raise SystemExit(1)
names=['arc-carbine','tide-staff','ember-orb']
for name in names:
 job=root/(name+'.job')
 if not job.exists():
  img=base64.b64encode(Path('art/armory/references/'+name+'.png').read_bytes()).decode()
  res=api(body=dict(image_url='data:image/png;base64,'+img,ai_model='latest',should_texture=True,enable_pbr=True,should_remesh=True,target_polycount=18000,topology='triangle',target_formats=['glb']))
  job.write_text(res['result'])
  print(name,'submitted',flush=True)
while names:
 for name in names.copy():
  try:
   task=api('/'+(root/(name+'.job')).read_text())
   print(name,task['status'],task['progress'],task.get('consumed_credits',''),flush=True)
   if task['status']=='SUCCEEDED':
    link=task['model_urls']['glb']
    assert url.urlsplit(link).scheme=='https'
    with http.urlopen(link,timeout=150) as f: data=f.read()
    assert data[:4]==b'glTF'
    (root/(name+'.glb')).write_bytes(data)
    names.remove(name)
   elif task['status'] in ('FAILED','CANCELED','EXPIRED'):
    print(task.get('task_error')); names.remove(name)
  except (err.URLError,TimeoutError) as e:print(type(e).__name__)
 if names: time.sleep(16)
