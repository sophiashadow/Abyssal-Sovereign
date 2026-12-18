#!/usr/bin/env python3
"""Web-build smoke: load the exported HTML5 build in headless Chrome and
verify the engine boots and the browser AudioContext unlocks on the first
click (the web-audio failure mode behind silent Pages builds).

Usage: python3 tools/web_audio_smoke.py [serve_dir] [port]
  serve_dir defaults to build/web. Requires: google-chrome on PATH and
  python3-websocket-client. Exit 2 = environment missing (NOT_RUN),
  exit 1 = smoke failure, exit 0 = pass. A FRESH Chrome profile is used
  every run: Godot's service worker caches the .pck aggressively, and a
  reused profile silently serves stale builds (observed 2026-12-18).
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request

SERVE_DIR = sys.argv[1] if len(sys.argv) > 1 else "build/web"
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 8917
CDP_PORT = 9231


def fail(msg):
    print("FAIL:", msg)
    sys.exit(1)


def main():
    if shutil.which("google-chrome") is None:
        print("NOT_RUN: google-chrome not on PATH")
        sys.exit(2)
    try:
        import websocket
    except ImportError:
        print("NOT_RUN: python3 websocket-client not installed")
        sys.exit(2)
    if not os.path.isfile(os.path.join(SERVE_DIR, "index.html")):
        print("NOT_RUN: no web export at %s (run tools/export.sh web)" % SERVE_DIR)
        sys.exit(2)

    server = subprocess.Popen(
        [sys.executable, "-m", "http.server", str(PORT), "--bind", "127.0.0.1"],
        cwd=SERVE_DIR, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    profile = tempfile.mkdtemp(prefix="web-audio-smoke-")
    chrome = subprocess.Popen(
        ["google-chrome", "--headless=new", "--disable-gpu", "--no-sandbox",
         "--remote-debugging-port=%d" % CDP_PORT, "--user-data-dir=%s" % profile,
         "--window-size=1280,800", "about:blank"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        run_smoke(websocket)
    finally:
        chrome.terminate()
        server.terminate()
        shutil.rmtree(profile, ignore_errors=True)


def run_smoke(websocket):
    ws_url = None
    for _ in range(50):
        try:
            data = json.load(urllib.request.urlopen(
                "http://127.0.0.1:%d/json/version" % CDP_PORT, timeout=2))
            ws_url = data["webSocketDebuggerUrl"]
            break
        except Exception:
            time.sleep(0.4)
    if ws_url is None:
        fail("Chrome DevTools endpoint never came up")
    ws = websocket.create_connection(ws_url, timeout=30)
    counter = [0]

    def send(method, params=None, sid=None):
        counter[0] += 1
        msg = {"id": counter[0], "method": method, "params": params or {}}
        if sid:
            msg["sessionId"] = sid
        ws.send(json.dumps(msg))
        return counter[0]

    def pump(seconds):
        end = time.time() + seconds
        ws.settimeout(0.5)
        while time.time() < end:
            try:
                raw = ws.recv()
            except websocket.WebSocketTimeoutException:
                continue
            yield json.loads(raw)

    tid = send("Target.createTarget", {"url": "about:blank"})
    target_id = sid = None
    for msg in pump(3):
        if msg.get("id") == tid:
            target_id = msg["result"]["targetId"]
    att = send("Target.attachToTarget", {"targetId": target_id, "flatten": True})
    for msg in pump(3):
        if msg.get("id") == att:
            sid = msg["result"]["sessionId"]

    wrap = ("window.__ctxs=[];const A=window.AudioContext;"
            "if(A){window.AudioContext=function(...a){const c=new A(...a);"
            "window.__ctxs.push(c);return c;};}"
            "window.__ctxStates=()=>window.__ctxs.map(c=>c.state);")
    send("Page.addScriptToEvaluateOnNewDocument", {"source": wrap}, sid)
    send("Runtime.enable", {}, sid)
    send("Log.enable", {}, sid)
    send("Page.enable", {}, sid)
    send("Page.navigate", {"url": "http://127.0.0.1:%d/index.html" % PORT}, sid)

    booted = False
    exceptions = []

    def drain(seconds):
        nonlocal booted
        for msg in pump(seconds):
            method = msg.get("method", "")
            params = msg.get("params", {})
            if method == "Runtime.consoleAPICalled":
                text = " ".join(str(a.get("value", a.get("description", "")))
                                for a in params.get("args", []))
                if "Godot Engine" in text:
                    booted = True
            elif method == "Runtime.exceptionThrown":
                exceptions.append(str(params.get("exceptionDetails", {}))[:200])

    def evaluate(expr):
        rid = send("Runtime.evaluate", {"expression": expr, "returnByValue": True}, sid)
        for msg in pump(3):
            if msg.get("id") == rid:
                return msg.get("result", {}).get("result", {}).get("value")
        return None

    drain(14)
    if not booted:
        fail("engine never printed its boot line")
    before = evaluate("window.__ctxStates ? window.__ctxStates() : null")
    print("AudioContext at boot:", before)
    send("Input.dispatchMouseEvent",
         {"type": "mousePressed", "x": 640, "y": 360, "button": "left", "buttons": 1, "clickCount": 1}, sid)
    send("Input.dispatchMouseEvent",
         {"type": "mouseReleased", "x": 640, "y": 360, "button": "left", "buttons": 0, "clickCount": 1}, sid)
    drain(5)
    after = evaluate("window.__ctxStates ? window.__ctxStates() : null")
    print("AudioContext after click:", after)
    if exceptions:
        fail("page exceptions: %s" % exceptions[:2])
    if not after or "running" not in after:
        fail("AudioContext did not reach running after first click")
    print("PASS: web build boots, AudioContext unlocks on first click, no page exceptions")


if __name__ == "__main__":
    main()
