#!/usr/bin/env python3
"""Fail closed on Godot errors, missing completion markers, and timeouts.

Usage: python tests/run_headless.py --godot /path/to/godot
Optional positional paths select suites; defaults to every tests/test_*.gd.
Each suite must emit a line ending in 'tests passed.' and exit successfully.
Logs and a machine-readable report default to a temporary directory outside git.
"""
from __future__ import annotations
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ERROR = re.compile(r"SCRIPT ERROR:|(?:^|\n)\s*ERROR:|Parse Error:|Assertion failed", re.I)
PASS = re.compile(r"^.*tests passed\.$", re.M)

def run(command: list[str], timeout: int, project: Path, log: Path, marker: bool = False) -> dict:
    try:
        result = subprocess.run(command, cwd=project, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True, timeout=timeout,
                                env={**os.environ, "GODOT_SILENCE_ROOT_WARNING": "1"})
        output, code, timed_out = result.stdout, result.returncode, False
    except subprocess.TimeoutExpired as error:
        output = error.stdout or b""
        if isinstance(output, bytes):
            output = output.decode(errors="replace")
        code, timed_out = None, True
    log.write_text(output, encoding="utf-8")
    errors = bool(ERROR.search(output))
    completed = not marker or bool(PASS.search(output))
    return {"command": command, "returncode": code, "timed_out": timed_out,
            "engine_errors": errors, "completion_marker": completed,
            "passed": code == 0 and not errors and completed and not timed_out,
            "log": str(log)}

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suites", nargs="*")
    parser.add_argument("--godot", default=os.environ.get("GODOT_BIN") or shutil.which("godot") or shutil.which("godot4"))
    parser.add_argument("--timeout", type=int, default=120)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    if not args.godot:
        parser.error("Godot was not found. Specify --godot or GODOT_BIN.")
    project = Path(__file__).resolve().parents[1]
    output = args.output or Path(tempfile.mkdtemp(prefix="ledger-tests-"))
    output.mkdir(parents=True, exist_ok=True)
    version = subprocess.run([args.godot, "--version"], capture_output=True, text=True, timeout=15)
    if version.returncode != 0:
        parser.error("Godot --version failed")
    report = {"engine": version.stdout.strip(), "project": str(project), "checks": []}
    print("Engine:", report["engine"], flush=True)
    checks = report["checks"]
    checks.append(run([args.godot, "--headless", "--path", str(project), "--editor", "--import"],
                      args.timeout, project, output / "import.log"))
    print("Import:", "PASS" if checks[-1]["passed"] else "FAIL", flush=True)
    # A failed import cannot establish a trustworthy script environment.
    if checks[-1]["passed"]:
        suites = args.suites or [str(p.relative_to(project)) for p in sorted((project / "tests").glob("test_*.gd"))]
        for index, suite in enumerate(suites):
            resource = suite if suite.startswith("res://") else "res://" + suite.replace("\\", "/")
            result = run([args.godot, "--headless", "--path", str(project), "--script", resource],
                         args.timeout, project, output / f"{index:02}-{Path(suite).stem}.log", marker=True)
            checks.append(result)
            print(f"{suite}: {'PASS' if result['passed'] else 'FAIL'} ({result['log']})", flush=True)
    report["passed"] = bool(checks) and all(item["passed"] for item in checks)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print("Report:", output / "report.json", flush=True)
    return 0 if report["passed"] else 1

if __name__ == "__main__":
    sys.exit(main())
