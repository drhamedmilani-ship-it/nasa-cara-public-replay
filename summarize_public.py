import csv, json, pathlib, sys, collections
root=pathlib.Path(__file__).resolve().parent
method=sys.argv[1]
folder=root/"results"/method
rows=[]
for f in sorted(folder.glob("case_*.csv")):
    with f.open(newline="",encoding="utf-8-sig") as h: rows.extend(csv.DictReader(h))
assert len({r["CaseIndex"] for r in rows})==len(rows), "Duplicate cases"
counts=collections.Counter(r["Status"] for r in rows)
s={"method":method,"planned":53,"receipts":len(rows),"not_run":53-len(rows),"status_counts":dict(counts),"tolerance_counts":dict(collections.Counter(r["OfficialToleranceClass"] for r in rows)),"native_success":counts["EXECUTED"],"qualification":"PUBLIC_REFERENCE_REPLAY_ONLY", "SDMC":"NOT_REQUESTED"}
folder.mkdir(parents=True,exist_ok=True)
(folder/"summary.json").write_text(json.dumps(s,indent=2))
print(s)
if counts["EXECUTED"]!=53: raise SystemExit(1)
