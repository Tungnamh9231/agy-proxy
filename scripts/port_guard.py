#!/usr/bin/env python3
"""Preflight guard for start_proxy.bat.

Exit codes:
  0   port is free, start the server
  10  port is occupied by something that is not a healthy agy-proxy
  11  port is already serving a healthy agy-proxy instance

Codes 10 and 11 are deliberately above Python's own exit codes so a broken
guard falls through to a normal server start instead of being misread.
"""

from __future__ import annotations

import json
import socket
import sys
import urllib.error
import urllib.request

DEFAULT_PORT = 8001


def parse_port(argv: list[str]) -> int:
    port = DEFAULT_PORT
    for index, arg in enumerate(argv):
        if arg in ("--port", "-p") and index + 1 < len(argv):
            candidate = argv[index + 1]
            if candidate.isdigit():
                port = int(candidate)
        elif arg.startswith("--port="):
            candidate = arg.split("=", 1)[1]
            if candidate.isdigit():
                port = int(candidate)
    return port


def port_is_open(port: int) -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.settimeout(0.75)
        return sock.connect_ex(("127.0.0.1", port)) == 0


def proxy_is_healthy(port: int) -> bool:
    url = f"http://127.0.0.1:{port}/health"
    try:
        with urllib.request.urlopen(url, timeout=2.0) as response:
            payload = json.loads(response.read().decode("utf-8", "ignore"))
    except (urllib.error.URLError, TimeoutError, ValueError, OSError):
        return False
    return isinstance(payload, dict) and payload.get("status") == "ok"


def main() -> int:
    port = parse_port(sys.argv[1:])
    if not port_is_open(port):
        return 0

    if proxy_is_healthy(port):
        print(f"[Antigravity Proxy] Healthy instance already running: http://127.0.0.1:{port}/")
        return 11

    print(f"[Antigravity Proxy] Port {port} is already in use by another program.")
    print("[Antigravity Proxy] Close that program or start with --port <number>.")
    return 10


if __name__ == "__main__":
    raise SystemExit(main())
