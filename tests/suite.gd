extends SceneTree

# Shared harness for headless suites. Each passing check prints a line that
# begins with "PASS " for run_tests.py. Suites exit with their failure count.
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)
