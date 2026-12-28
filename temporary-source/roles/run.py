import concurrent.futures as futures, pathlib, subprocess
root=pathlib.Path(".tmp/roles/final").resolve()
def run(p):
 out=root/p.stem
 with out.open("w") as log:
  r=subprocess.run(["/Applications/Godot-4.7.2.app/Contents/MacOS/Godot","--headless","--log-file",str(out)+".log","--script",str(p)],stdout=log,stderr=subprocess.STDOUT,timeout=300)
 data=out.read_text()
 n=data.count("PASS ")
 ok=not r.returncode and "SCRIPT ERROR:" not in data and n and "SHADER ERROR:" not in data
 print("ok" if ok else "FAIL",p,n,flush=True)
 return n if ok else 0
with futures.ThreadPoolExecutor(max_workers=3) as pool:
 tests=sorted((p for p in pathlib.Path(".").glob("test*.gd") if p.name!="test_comms.gd"),key=lambda p:p.stem not in ("test_matchups","test_king_army","test_tutorial"))
 results=list(pool.map(run,tests))
 print(len(results),sum(results),results.count(0))
