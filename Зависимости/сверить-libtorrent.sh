#!/bin/bash
set -euo pipefail
# Из корня. Для проверки родства нужны свежие ответы GitHub.
umask 077
mkdir -p .fum-sdk
for repo in try_signal libtorrent; do
    for owner in fum-lab arvidn; do
        gh api "https://api.github.com/repos/$owner/$repo" > ".fum-sdk/lt-$owner-$repo.data"
    done
done
/usr/bin/env -i PATH=/usr/bin:/bin LC_ALL=C GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_ATTR_NOSYSTEM=1 /opt/homebrew/bin/python3 -I -S -B -c '
import sys,subprocess
original=subprocess.run
def git(argv,**kw):
    assert argv[0]=="git" and kw.get("cwd")
    kw["env"].update(GIT_NO_LAZY_FETCH="1",GIT_NO_REPLACE_OBJECTS="1",GIT_OPTIONAL_LOCKS="0",GIT_CONFIG_NOSYSTEM="1",GIT_CONFIG_GLOBAL="/dev/null",GIT_ATTR_NOSYSTEM="1",GIT_DISCOVERY_ACROSS_FILESYSTEM="1")
    return original([argv[0],"-C",str(kw["cwd"]),*argv[1:]],**kw)
subprocess.run=git
import json,hashlib
from pathlib import Path
sys.path.insert(0,"Инструменты/fum-proverka-git-zavisimostej/scripts")
import подготовка_зависимостей as p
g=json.loads(Path("Зависимости/граф-libtorrent.json").read_bytes())
for spec,repo in [(g["родитель"],"libtorrent"),(g["листья"][0],"try_signal")]:
    a={}
    for role,owner in [("форк","fum-lab"),("оригинал","arvidn")]:
        f=Path.cwd()/".fum-sdk"/f"lt-{owner}-{repo}.data"
        a[role]={"адрес":f"https://api.github.com/repos/{owner}/{repo}","путь":str(f),"хэш_байтов":hashlib.sha256(f.read_bytes()).hexdigest()}
    if repo=="libtorrent":
        d=p.исходный.DependencySpec(*(spec[k] for k in ["адрес_форка","адрес_оригинала","путь","ревизия"]))
        p.исходный.проверить_первичное_родство(d,a,p.разобрать_объект)
    else:
        spec["первичные_ответы"]=a
p.проверить_форму_графа(g,d)
root=Path.cwd()/d.path
p.проверить_дерево_графа(root,d.revision,g)
p.проверить_готовность_графа(root,g)
print("Проверен граф libtorrent")
'
