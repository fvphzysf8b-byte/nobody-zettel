#!/usr/bin/env python3
"""Nobody-Zettel: alle schicken anonym Text vom Handy, das iPad mischt und zeigt.

Start:  python3 server.py   (oder start.command doppelklicken)
Handys: http://<IP-des-Macs>:8710
iPad:   http://<IP-des-Macs>:8710/leiter
"""
import json
import random
import socket
import subprocess
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

PORT = 8710
MAX_LEN = 600
MAX_ENTRIES = 300
HERE = Path(__file__).resolve().parent

lock = threading.Lock()
state = {"round": 1, "entries": []}


def lan_ip():
    # Erst das WLAN/Ethernet des Macs (en0/en1), damit kein VPN-Adapter gewinnt.
    for iface in ("en0", "en1"):
        try:
            ip = subprocess.run(["ipconfig", "getifaddr", iface], capture_output=True,
                                text=True, timeout=2).stdout.strip()
        except (OSError, subprocess.SubprocessError):
            ip = ""
        if ip:
            return ip
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("10.255.255.255", 1))
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def send_json(self, data, code=200):
        body = json.dumps(data).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def send_page(self, name):
        body = (HERE / name).read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def read_json(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0 or n > 10_000:
            return {}
        try:
            return json.loads(self.rfile.read(n))
        except ValueError:
            return {}

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in ("/", "/index.html"):
            return self.send_page("spieler.html")
        if path in ("/leiter", "/leiter/"):
            return self.send_page("leiter.html")
        if path == "/api/status":
            with lock:
                return self.send_json({"round": state["round"], "count": len(state["entries"]),
                                       "join": f"http://{lan_ip()}:{PORT}"})
        self.send_error(404)

    def do_POST(self):
        path = self.path.split("?")[0]
        data = self.read_json()
        if path == "/api/send":
            text = str(data.get("text", "")).strip()[:MAX_LEN]
            if not text:
                return self.send_json({"ok": False, "error": "Leer"}, 400)
            with lock:
                if len(state["entries"]) >= MAX_ENTRIES:
                    return self.send_json({"ok": False, "error": "Voll"}, 400)
                state["entries"].append(text)
                return self.send_json({"ok": True, "round": state["round"]})
        if path == "/api/shuffle":
            with lock:
                items = state["entries"][:]
            random.shuffle(items)
            return self.send_json({"items": items, "round": state["round"]})
        if path == "/api/reset":
            with lock:
                state["entries"].clear()
                state["round"] += 1
                return self.send_json({"ok": True, "round": state["round"]})
        self.send_error(404)


if __name__ == "__main__":
    ip = lan_ip()
    print("\n  Nobody-Zettel läuft.\n")
    print(f"  Handys:  http://{ip}:{PORT}")
    print(f"  iPad:    http://{ip}:{PORT}/leiter\n")
    print("  Alle müssen im selben WLAN sein. Beenden mit Ctrl+C.\n")
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
