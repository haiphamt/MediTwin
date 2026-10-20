"""Check local Dart imports and the SQLite assets shipped with the patient app.

Run from any directory with Python; no Flutter packages or database are required.
An unreachable Dart file is an inventory item, not an automatic deletion request.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
PROJECTS = ("MediTwinUI", "AdminDoctorUI", "AdminDoctorUI/admin_web")


def inspect_project(project: str) -> dict:
    base = ROOT / project
    package = re.search(r"^name:\s*(\S+)", (base / "pubspec.yaml").read_text(encoding="utf-8"), re.M)[1]
    files = {p.resolve() for p in (base / "lib").rglob("*.dart")}
    missing = []

    def dependencies(path: Path) -> list[Path]:
        source = re.sub(r"/\*.*?\*/", "", path.read_text(encoding="utf-8"), flags=re.S)
        targets = []
        for uri in re.findall(r"^\s*(?:import|export|part)\s+['\"]([^'\"]+)['\"]", source, re.M):
            if uri.startswith(f"package:{package}/"):
                target = base / "lib" / uri.split("/", 1)[1]
            elif ":" not in uri:
                target = path.parent / uri
            else:
                continue
            target = target.resolve()
            if not target.exists():
                missing.append({"file": path.relative_to(ROOT).as_posix(), "import": uri})
            elif target in files:
                targets.append(target)
        return targets

    graph = {p: dependencies(p) for p in files}
    roots = [p for p in files if p.parent == base / "lib" and (p.name == "main.dart" or p.name.startswith("main_"))]
    for folder in ("test", "integration_test"):
        for test in (base / folder).rglob("*.dart"):
            roots.extend(dependencies(test))
    reachable = set()
    while roots:
        path = roots.pop()
        if path not in reachable:
            reachable.add(path)
            roots.extend(graph.get(path, ()))
    return {
        "files": len(files),
        "unreachable": sorted(p.relative_to(ROOT).as_posix() for p in files - reachable),
        "missing_imports": missing,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inventory", type=Path)
    args = parser.parse_args()
    results = {project: inspect_project(project) for project in PROJECTS}
    errors = [issue for result in results.values() for issue in result["missing_imports"]]
    source = ROOT / "database/sqlite/migrations"
    assets = ROOT / "MediTwinUI/assets/migrations"
    names = {p.name for p in source.glob("*.sql")} | {p.name for p in assets.glob("*.sql")}
    for name in sorted(names):
        expected, packaged = source / name, assets / name
        if not expected.exists() or not packaged.exists() or expected.read_bytes() != packaged.read_bytes():
            errors.append({"migration_mismatch": name})
    if args.inventory:
        args.inventory.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
    for project, result in results.items():
        print(f"{project}: {result['files']} Dart files, {len(result['unreachable'])} unreachable, {len(result['missing_imports'])} missing imports")
    print(f"SQLite migration assets: {len(names)} checked")
    if errors:
        print(json.dumps(errors, ensure_ascii=False, indent=2))
        return 1
    print("Project file checks passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
