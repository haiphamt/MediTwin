"""Reuse the upstream DAV adapter. Defaults to preflight; never publish a release."""

import argparse
import os
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("preflight", "import"), default="preflight", nargs="?")
    parser.add_argument("--source-repo", type=Path, default=ROOT.parents[1] / "medi-drug-database")
    parser.add_argument("--target-url", default=os.getenv("DRUG_DATABASE_URL", os.getenv("DRUG_DB_URL", "")))
    parser.add_argument("--report", type=Path, default=ROOT / ".local" / "dav-preflight.json")
    parser.add_argument("--execute", action="store_true", help="Commit an internal ingest; does not approve public use.")
    args = parser.parse_args()
    source = args.source_repo.resolve()
    if not (source / "meditwin_etl" / "adapters" / "dav_snapshot_v01.py").is_file():
        parser.error("Source repository is missing the DAV v0.1 adapter.")
    if args.action == "import" and not args.target_url:
        parser.error("Set DRUG_DATABASE_URL/DRUG_DB_URL or --target-url to an isolated import target.")
    if args.execute and args.action != "import":
        parser.error("--execute requires the import action.")
    command = [sys.executable, "-m", "meditwin_etl.adapters.dav_snapshot_v01", args.action,
        "--source-file", str(source / "raw_data" / "json_api" / "dav_raw_data_full.json"),
        "--source-code", "DRUGBANK_VN", "--manifest", str(source / "config" / "meditwin_v01_dav_snapshot.internal.json"),
        "--report", str(args.report.resolve())]
    if args.target_url:
        command += ["--target-url", args.target_url]
    if args.execute:
        command.append("--execute")
    # The upstream module imports only psycopg and ijson; avoid installing its entire ETL stack.
    environment = dict(os.environ, PYTHONPATH=str(source))
    raise SystemExit(subprocess.call(command, cwd=source, env=environment))


if __name__ == "__main__":
    main()
