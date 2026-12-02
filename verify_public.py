import hashlib, json, pathlib, subprocess
root=pathlib.Path(__file__).resolve().parent
sdk=root/"upstream"
pins=json.loads((root/"PUBLIC_PINS.json").read_text())
assert subprocess.check_output(["git","-C",str(sdk),"rev-parse","HEAD"],text=True).strip()==pins["commit"], "Wrong upstream revision"
fail=[]
for f in pins["files"]:
    p=sdk/f["path"]
    if not p.is_file(): fail.append([f["path"],"MISSING"]); continue
    b=p.read_bytes()
    if b.startswith(b"version https://git-lfs.github.com/spec/"): fail.append([f["path"],"LFS_POINTER"]); continue
    if len(b)!=f["size"] or hashlib.sha256(b).hexdigest()!=f["sha256"]: fail.append([f["path"],"HASH_MISMATCH"])
receipt={"commit":pins["commit"],"verified":len(pins["files"])-len(fail),"expected":len(pins["files"]),"failures":fail}
(root/"source_verification.json").write_text(json.dumps(receipt,indent=2))
print(receipt)
if fail: raise SystemExit(1)
