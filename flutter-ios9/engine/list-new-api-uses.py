# Lists calls to system features newer than iOS 9 that no @available check protects (the normal build hides them).
# usage: ENGINE_SRC=... python3 list-new-api-uses.py
import json,subprocess,re,collections,os
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.environ['ENGINE_SRC']+'/out/ios_release_arm')
db=[e for e in json.load(open('compile_commands.json')) if re.search(r'(shell/platform/darwin|fml/platform/darwin)/.*\.mm?$',e['file']) and 'Test' not in e['file'] and '--target=armv7' in e['command']]
def run(e):
    c=re.sub(r' -o \S+',' -o /dev/null',e['command']); c=re.sub(r'-MMD -MF +\S+','',c)
    c=c.replace(' -Wno-unguarded-availability','')+' -Wunguarded-availability -Wunguarded-availability-new -fno-color-diagnostics'
    r=subprocess.run(c,shell=True,cwd=e['directory'],capture_output=True,text=True); return r.returncode,r.stderr,e['file']
w=set()
for r,s,f in ThreadPoolExecutor(10).map(run,db):
    if r: print('FAIL',f,s[-300:])
    for l in s.splitlines():
        m=re.match(r'\S*?([\w+.]+):(\d+):\d+: warning: (.*only available.*)',l)
        if m: w.add((m[1],int(m[2]),m[3][:80]))
print(len(db),len(w),collections.Counter(x[0] for x in w))
for x in sorted(w): print('%s:%d %s'%x)
