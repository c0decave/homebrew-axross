#!/usr/bin/env python3
"""Emulate `brew update-python-resources`: resolve the dependency closure of root
packages at the versions pinned in the hash-pinned lock file, and print Homebrew
`resource` blocks (PyPI sdist URL + sha256 from the PyPI JSON API).

usage: gen_resources.py LOCKFILE ROOT[,ROOT...] [--skip NAME,NAME...]
Markers: simplified (extras, win32/Windows/cygwin and python<3.11 are dropped;
everything else is kept). Review the output; `brew update-python-resources` is the
authority and should be run on a Mac / Linuxbrew before release.
"""
import json, re, sys, urllib.request

def norm(n): return re.sub(r"[-_.]+", "-", n).lower()

def lock_versions(path):
    v = {}
    for line in open(path):
        m = re.match(r"^([A-Za-z0-9_.-]+)==([^\s;\\]+)", line)
        if m: v[norm(m.group(1))] = m.group(2)
    return v

def pypi(name, ver):
    with urllib.request.urlopen(f"https://pypi.org/pypi/{name}/{ver}/json", timeout=30) as r:
        return json.load(r)

def keep(req):
    if ";" not in req: return True
    marker = req.split(";", 1)[1]
    if "extra" in marker: return False
    if re.search(r"win32|[Ww]indows|cygwin|msys", marker) and "!=" not in marker: return False
    if re.search(r"python_version\s*<\s*['\"]3\.(0|1[0-1]?)['\"]", marker): return False
    return True

def main():
    lock, roots = sys.argv[1], [norm(x) for x in sys.argv[2].split(",")]
    skip = set()
    if "--skip" in sys.argv:
        skip = {norm(x) for x in sys.argv[sys.argv.index("--skip") + 1].split(",")}
    pins = lock_versions(lock)
    seen, order, queue = set(), [], list(roots)
    while queue:
        n = queue.pop(0)
        if n in seen or n in skip: continue
        seen.add(n)
        if n not in pins:
            sys.stderr.write(f"WARNING: {n} not pinned in lock, skipped\n"); continue
        d = pypi(n, pins[n])
        sd = [u for u in d["urls"] if u["packagetype"] == "sdist"]
        if not sd:
            sys.stderr.write(f"WARNING: {n} {pins[n]} has no sdist on PyPI\n"); continue
        order.append((n, d["info"]["name"], pins[n], sd[0]["url"], sd[0]["digests"]["sha256"]))
        for r in d["info"].get("requires_dist") or []:
            if keep(r):
                queue.append(norm(re.split(r"[ ;<>=!~\[(]", r.strip(), 1)[0]))
    for n, real, ver, url, sha in sorted(order):
        print(f'  resource "{n}" do\n    url "{url}"\n    sha256 "{sha}"\n  end\n')

main()
