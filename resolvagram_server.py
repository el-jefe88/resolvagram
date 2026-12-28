#!/usr/bin/env python3
"""Resolvagram local helper.

Serves resolvagram.html and runs insta_ready.sh for it, so you can enter clip
paths in the browser and finish the conversion there. Fully offline, standard
library only, and it listens on 127.0.0.1 so only this computer can reach it.

Usage:  python3 resolvagram_server.py [--port 8765] [--no-open]
Stop:   Ctrl+C
"""
import argparse, json, os, re, subprocess, threading, webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "insta_ready.sh")
PAGE = os.path.join(HERE, "resolvagram.html")
FORMATS = {"keep", "reel", "portrait", "square", "landscape"}
LOCAL = ("127.0.0.1", "localhost")


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.0"

    def log_message(self, *args):
        pass

    def _local_only(self):
        host = (self.headers.get("Host") or "").rsplit(":", 1)[0]
        origin = self.headers.get("Origin")
        if host not in LOCAL:
            return False
        if origin and re.sub(r"^https?://", "", origin).rsplit(":", 1)[0] not in LOCAL:
            return False
        return True

    def _send(self, code, body, ctype="application/json"):
        data = body if isinstance(body, bytes) else body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if not self._local_only():
            return self._send(403, '{"error":"forbidden"}')
        if self.path in ("/", "/index.html"):
            with open(PAGE, "rb") as f:
                return self._send(200, f.read(), "text/html; charset=utf-8")
        if self.path == "/api/ping":
            return self._send(200, '{"ok":true}')
        self._send(404, '{"error":"not found"}')

    def do_POST(self):
        ctype = self.headers.get("Content-Type") or ""
        if not self._local_only() or self.path != "/api/convert" or "application/json" not in ctype:
            return self._send(403, '{"error":"forbidden"}')
        try:
            req = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))))
            workdir = os.path.expanduser(str(req.get("workdir") or "").strip()) or os.getcwd()
            files = [str(f) for f in req["files"] if str(f).strip()]
            fmt, fps = str(req.get("format", "keep")), str(req.get("fps", "30"))
            crf = int(req.get("crf", 20))
            outdir = str(req.get("outdir") or "instagram_ready")
            assert files and fmt in FORMATS and 14 <= crf <= 30
            assert fps == "keep" or fps.isdigit()
        except Exception:
            return self._send(400, '{"error":"bad request"}')

        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Cache-Control", "no-cache")
        self.end_headers()

        def say(text):
            self.wfile.write((text + "\n").encode())
            self.wfile.flush()

        proc = None
        try:
            if not os.path.isdir(workdir):
                return say("The working folder does not exist: " + workdir)
            cmd = ["bash", SCRIPT, "--format", fmt, "--fps", fps, "--crf", str(crf), "--outdir", outdir]
            if req.get("force"):
                cmd.append("--force")
            cmd += ["--"] + files
            say("Working folder: " + workdir)
            proc = subprocess.Popen(cmd, cwd=workdir, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            buf = b""
            while True:
                chunk = proc.stdout.read1(1024)
                if not chunk:
                    break
                buf += chunk
                *lines, buf = re.split(rb"[\r\n]", buf)
                for line in lines:
                    if line.strip():
                        say(line.decode(errors="replace"))
            code = proc.wait()
            say("Finished OK." if code == 0 else "Finished with problems (exit code %d)." % code)
        except (BrokenPipeError, ConnectionResetError):
            if proc:
                proc.kill()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--port", type=int, default=8765)
    ap.add_argument("--no-open", action="store_true", help="do not open the browser automatically")
    args = ap.parse_args()
    if not os.path.exists(SCRIPT):
        raise SystemExit("insta_ready.sh must be in the same folder as resolvagram_server.py.")
    try:
        server = ThreadingHTTPServer(("127.0.0.1", args.port), Handler)
    except OSError:
        raise SystemExit("Port %d is busy. Resolvagram may already be running. "
                         "Close it, or try: python3 resolvagram_server.py --port %d" % (args.port, args.port + 1))
    url = "http://127.0.0.1:%d/" % args.port
    print("Resolvagram is running at " + url + "\nPress Ctrl+C to stop.")
    if not args.no_open:
        threading.Timer(0.6, lambda: webbrowser.open(url)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    main()
