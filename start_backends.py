"""Unified local backend launcher for the Elly User Business Console.

Starts all local backend services required by the integrated Flutter features:
  - Productivity & Work Intelligence (FastAPI) -> http://localhost:8001
  - Market Research Assistant (FastAPI)        -> http://localhost:8002
  - Universal Generator Core API (FastAPI)     -> http://localhost:8003
  - Universal Generator Excel API (Flask)      -> http://localhost:5000
  - Universal Generator PPTX API (Node/Express)-> http://localhost:3001
"""

from __future__ import annotations

import argparse
import os
import shutil
import signal
import subprocess
import sys
import threading
import time
from dataclasses import dataclass
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent


@dataclass
class ServiceSpec:
    key: str
    name: str
    port: int
    cmd: list[str]
    cwd: Path
    optional: bool = False


def resolve_python() -> str:
    """Prefer the repository .venv interpreter when available."""
    candidates = [
        ROOT_DIR / ".venv" / "bin" / "python",
        ROOT_DIR / ".venv" / "Scripts" / "python.exe",
    ]
    for candidate in candidates:
        if candidate.exists():
            return str(candidate)
    return sys.executable


def build_services() -> list[ServiceSpec]:
    py = resolve_python()
    node = shutil.which("node")

    services = [
        ServiceSpec(
            key="finance",
            name="Business Console F1-F4",
            port=8004,
            cmd=[py, "main.py"],
            cwd=ROOT_DIR / "Features" / "Business-Console-F1-F4_UBC" / "backend",
        ),
        ServiceSpec(
            key="productivity",
            name="Productivity & Work Intelligence",
            port=8001,
            cmd=[py, "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8001"],
            cwd=ROOT_DIR / "Features" / "Productivity-and-Work-Intelligence_UBC" / "backend",
        ),
        ServiceSpec(
            key="market",
            name="Market Research Assistant",
            port=8002,
            cmd=[py, "server.py"],
            cwd=ROOT_DIR / "Features" / "Market-Research-Assistant_UBC",
        ),
        ServiceSpec(
            key="universal",
            name="Universal Generator Core",
            port=8003,
            cmd=[py, "UG_main.py"],
            cwd=ROOT_DIR / "Features" / "Universal-Generator_UBC" / "f3" / "backend",
        ),
        ServiceSpec(
            key="excel",
            name="Universal Generator Excel",
            port=5000,
            cmd=[py, str(Path("excel_Gen") / "app.py")],
            cwd=ROOT_DIR / "Features" / "Universal-Generator_UBC" / "f3" / "backend",
        ),
    ]

    pptx_dir = ROOT_DIR / "Features" / "Universal-Generator_UBC" / "f3" / "backend" / "powerpoint_Gen"
    if node and (pptx_dir / "node_modules").exists():
        services.append(
            ServiceSpec(
                key="pptx",
                name="Universal Generator PPTX",
                port=3001,
                cmd=[node, "server.js"],
                cwd=pptx_dir,
                optional=True,
            )
        )
    else:
        print(
            "[WARN] Skipping Universal Generator PPTX service (port 3001): "
            "ensure Node.js is installed and run `npm install` in "
            f"{pptx_dir}."
        )

    return services


def stream_logs(prefix: str, proc: subprocess.Popen[str]) -> None:
    assert proc.stdout is not None
    for line in proc.stdout:
        sys.stdout.write(f"[{prefix}] {line}")
        sys.stdout.flush()


def main() -> int:
    parser = argparse.ArgumentParser(description="Run all Elly local backends.")
    parser.add_argument(
        "--only",
        nargs="+",
        choices=["finance", "productivity", "market", "universal", "excel", "pptx"],
        help="Optional subset of services to launch.",
    )
    parser.add_argument(
        "--public-ports",
        action="store_true",
        help="In GitHub Codespaces, mark backend ports public for cross-origin Web preview.",
    )
    args = parser.parse_args()

    services = build_services()
    if args.only:
        selected = set(args.only)
        services = [s for s in services if s.key in selected]

    if not services:
        print("No matching services selected.")
        return 1

    env = os.environ.copy()
    env.setdefault("PYTHONUNBUFFERED", "1")
    env.setdefault("PYTHONIOENCODING", "utf-8")

    processes: list[tuple[ServiceSpec, subprocess.Popen[str]]] = []
    threads: list[threading.Thread] = []

    def shutdown(*_args: object) -> None:
        print("\nStopping all backend services...")
        for _, proc in processes:
            if proc.poll() is None:
                proc.terminate()
        deadline = time.time() + 5
        for _, proc in processes:
            remaining = max(0.1, deadline - time.time())
            try:
                proc.wait(timeout=remaining)
            except subprocess.TimeoutExpired:
                proc.kill()

    signal.signal(signal.SIGINT, shutdown)
    if hasattr(signal, "SIGTERM"):
        signal.signal(signal.SIGTERM, shutdown)

    print("Starting Elly local backend services:")
    codespace_name = os.getenv("CODESPACE_NAME")
    codespace_domain = os.getenv("GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN", "app.github.dev")
    is_codespaces = os.getenv("CODESPACES") == "true" and bool(codespace_name)

    if is_codespaces and args.public_ports and shutil.which("gh"):
        port_args = [f"{s.port}:public" for s in services]
        subprocess.run(
            ["gh", "codespace", "ports", "visibility", *port_args, "-c", codespace_name],
            check=False,
        )

    for spec in services:
        url = (
            f"https://{codespace_name}-{spec.port}.{codespace_domain}"
            if is_codespaces
            else f"http://localhost:{spec.port}"
        )
        print(f"  - {spec.name:<34} {url}")
        proc = subprocess.Popen(
            spec.cmd,
            cwd=str(spec.cwd),
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        processes.append((spec, proc))
        t = threading.Thread(target=stream_logs, args=(spec.key, proc), daemon=True)
        t.start()
        threads.append(t)

    if is_codespaces and not args.public_ports:
        ports_str = " ".join(f"{s.port}:public" for s in services)
        print(
            "\n[Codespaces] If opening Flutter Web at https://<codespace>-8080."
            f"{codespace_domain}, make backend ports public (or pass --public-ports):\n"
            f"  gh codespace ports visibility {ports_str} -c {codespace_name}"
        )

    print("\nAll services launched. Press Ctrl+C to stop.\n")

    try:
        while True:
            time.sleep(1.0)
            for spec, proc in processes:
                code = proc.poll()
                if code is not None:
                    print(f"[{spec.key}] exited with code {code}")
                    if not spec.optional:
                        shutdown()
                        return code if code != 0 else 1
    except KeyboardInterrupt:
        shutdown()
        return 0


if __name__ == "__main__":
    raise SystemExit(main())
