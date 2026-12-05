import sys,re,datetime,subprocess
f="PORT_CONTEXT.md"
a=sys.argv[1:]
t=open(f).read()
d=datetime.date.today().isoformat()
def sec(t,h,b): return re.sub(r"(## "+re.escape(h)+r"[^\n]*\n)(.*?)(?=\n## |\Z)",lambda x:x.group(1)+b.replace("\\n","\n").strip()+"\n",t,count=1,flags=re.S)
m=None
for k,v in zip(a[::2],a[1::2]):
    if k=="--milestone":
        m=v;t=t.replace("## Milestone log (newest first)\n","## Milestone log (newest first)\n- "+d+": "+v+"\n",1)
    elif k=="--finding":
        t=t.replace("\n\n## Design direction","\n"+v.replace("\\n","\n")+"\n\n## Design direction",1)
    elif k=="--set":
        h,b=v.split("=",1);t=sec(t,h,b)
open(f,"w").write(t)
subprocess.run(["git","add","-A","PORT_CONTEXT.md","tools/ctx_update.py"])
subprocess.run(["git","commit","-q","-m","context: "+(m or "update")])
subprocess.run(["git","push","-q","myfork","ios-port"])
