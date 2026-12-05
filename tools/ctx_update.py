import sys,re,datetime,subprocess
f="PORT_CONTEXT.md"
a=sys.argv[1:]
t=open(f).read()
d=datetime.date.today().isoformat()
def arg(k): return a[a.index(k)+1] if k in a else None
def sec(t,h,b): return re.sub(r"(## "+re.escape(h)+r"[^\n]*\n)(.*?)(?=\n## )",lambda x:x.group(1)+b.replace("\\n","\n").strip()+"\n",t,count=1,flags=re.S)
m=arg("--milestone");p=arg("--position");n=arg("--next");fi=arg("--finding")
if m: t=t.replace("## Milestone log (newest first)\n","## Milestone log (newest first)\n- "+d+": "+m+"\n",1)
if p: t=sec(t,"Current position",p)
if n: t=sec(t,"Next steps",n)
if fi: t=t.replace("\n\n## Design direction","\n"+fi.replace("\\n","\n")+"\n\n## Design direction",1)
open(f,"w").write(t)
subprocess.run(["git","add","-A","PORT_CONTEXT.md","tools/ctx_update.py"])
subprocess.run(["git","commit","-q","-m","context: "+(m or "update")])
subprocess.run(["git","push","-q","myfork","ios-port"])
