"""Export the standard parametric models with OpenSCAD; Python standard library only."""
from __future__ import annotations
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent

def find_openscad(explicit=None):
    candidates = [explicit] if explicit else [
        r"C:\Program Files\OpenSCAD (Nightly)\openscad.com",
        shutil.which("openscad"), shutil.which("openscad.com")]
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            return str(candidate)
    raise SystemExit("OpenSCAD 2023+ / development snapshot not found; use --openscad PATH.")

def positive_integer(text):
    try:
        value = int(text)
    except ValueError:
        raise argparse.ArgumentTypeError("use a positive integer; fractional units are forbidden")
    if value < 1:
        raise argparse.ArgumentTypeError("use a positive integer")
    return value

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--height", type=positive_integer, default=2, help="case height in 25 mm units")
    parser.add_argument("--openscad")
    parser.add_argument("--output", type=Path, default=ROOT/"exports")
    parser.add_argument("--jobs", type=positive_integer, default=3)
    parser.add_argument("--formats", nargs="+", choices=["stl","3mf"], default=["stl","3mf"])
    parser.add_argument("--models",nargs="+",help="export only these model stems, merging the manifest")
    args = parser.parse_args()
    executable = find_openscad(args.openscad)
    version_result = subprocess.run([executable,"--version"],capture_output=True,text=True)
    version = (version_result.stdout+version_result.stderr).strip()
    out = args.output.resolve()
    out.mkdir(parents=True,exist_ok=True)
    logs = ROOT/"checks"/"logs"
    logs.mkdir(parents=True,exist_ok=True)
    models = []
    case = f"4U4V{args.height}H"
    for part in ["box","lid","latch"]:
        # One latch file is printed twice; six M3x30 screws complete the assembly.
        models.append((f"Case_{case}_{part}","standard_rugged_box.scad",
                       {"part":part,"case_h":args.height},2 if part=="latch" else 1))
    for u,v,h in [(1,1,0.5),(1,1,1),(1,1,1.5),(1,1,2),(1,4,1),(2,2,0.5),(2,2,1),(4,4,2),(4,4,4)]:
        models.append((f"Cup_{u}U{v}V{h}H","standard_cup.scad",
                       {"cup_u":u,"cup_v":v,"cup_h":h},1))
    if args.models:
        known={model[0] for model in models}
        unknown=set(args.models)-known
        if unknown: raise SystemExit("Unknown model: "+", ".join(sorted(unknown)))
        models=[model for model in models if model[0] in args.models]

    def render(task):
        stem,source,defines,quantity,fmt = task
        output = out/f"{stem}.{fmt}"
        # The original rugged shell has near-coplanar features: CGAL produces
        # consistently watertight shells and the shortened cup mouth chamfer.
        robust = not stem.endswith("_latch")
        cmd=[executable,"--backend=CGAL" if robust else "--backend=Manifold"]
        if fmt=="stl": cmd += ["--export-format","asciistl" if robust else "binstl"]
        for key,value in defines.items():
            cmd += ["-D",f"{key}={json.dumps(value)}"]
        cmd += ["-o",str(output),str(ROOT/source)]
        result=subprocess.run(cmd,cwd=ROOT,capture_output=True,text=True,encoding="utf-8",errors="replace")
        log=result.stdout+result.stderr
        (logs/f"{stem}_{fmt}.log").write_text(log,encoding="utf-8")
        ok=result.returncode==0 and output.is_file() and "ERROR:" not in log and "WARNING:" not in log
        print(f"{'OK' if ok else 'FAILED'} {output.name}",flush=True)
        return {"file":output.name,"source":source,"parameters":defines,
                "quantity":quantity,"format":fmt,"backend":"CGAL" if robust else "Manifold",
                "ok":ok,"exit_code":result.returncode}

    tasks=[(*model,fmt) for model in models for fmt in args.formats]
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results=list(pool.map(render,tasks))
    if args.models and (out/"manifest.json").exists():
        previous=json.loads((out/"manifest.json").read_text(encoding="utf-8"))
        replaced={row["file"] for row in results}
        results += [row for row in previous["files"] if row["file"] not in replaced]
        results.sort(key=lambda row:row["file"])
    manifest={"openscad":version,"case_model":case,"unit_mm":[42,42,25],
              "hardware":"6 x M3x30 socket-head screws",
              "case_stacking":False,"standards_revision":"shallow-interface-v2-light-walls",
              "lid":"Flat outer roof with 1.5 mm internal male bosses; original lid depth retained.",
              "cup":{"wall_mm":1.0,"mouth_wall_mm":1.2,"minimum_H":0.5,"H_step":0.5,"male_height_mm":1.5,
                     "flat_inner_floor_z_mm":2.7,"plate_above_bearing_plane_mm":1.2},
              "notes":"Cup H is stacking pitch; physical height adds the 1.5 mm bottom interface.",
              "files":results}
    (out/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    if not all(row["ok"] for row in results):
        raise SystemExit("Export failed; inspect checks/logs.")

if __name__=="__main__": main()
