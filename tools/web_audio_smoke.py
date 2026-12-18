#!/usr/bin/env python3
"""Web-build smoke: load the exported HTML5 build in headless Chrome and
verify the engine boots, the browser AudioContext unlocks on the first
click, and the Master output actually carries a non-zero signal to the
AudioDestinationNode after a desktop mouse click and after a mobile touch tap.

`AudioContext.state === "running"` alone is not enough: on single-threaded
Godot 4.7.2 web exports a runtime `AudioServer.add_bus()` disconnects Master
from the destination (Godot issue #119026), so the context can be running and
streams "playing" while the output is silent. The probe taps every node that
connects to the destination with an AnalyserNode, samples RMS/peak every
50 ms, and records destination disconnects. Both passes must show peak > 0
and RMS > 0 after the gesture, and no node feeding the destination may be
disconnected from it.

Usage: python3 tools/web_audio_smoke.py [serve_dir] [port]
  serve_dir defaults to build/web. Requires: google-chrome on PATH and
  python3-websocket-client. Exit 2 = environment missing (NOT_RUN),
  exit 1 = smoke failure, exit 0 = pass. A FRESH Chrome profile is used
  every run: Godot's service worker caches the .pck aggressively, and a
  reused profile silently serves stale builds (observed 2026-12-18).
  Each pass (desktop-click, mobile-tap) also gets a fresh profile.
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

WRAP = r"""(()=>{window.__ctxs=[];window.__log=[];
const A=window.AudioContext||window.webkitAudioContext;
if(!A){return;}
const W=function(...a){const c=new A(...a);window.__ctxs.push(c);return c;};
W.prototype=A.prototype; Object.setPrototypeOf(W,A); window.AudioContext=W;
window.__dest=[];window.__disc=[];window.__an=[];
const isDest=d=>{try{return d instanceof AudioDestinationNode;}catch(e){return false;}};
const od=AudioNode.prototype.disconnect;
AudioNode.prototype.disconnect=function(...a){try{ if(window.__dest.includes(this) && (a.length===0 || a.some(isDest))) window.__disc.push((this.constructor&&this.constructor.name)+' disconnected from destination t='+performance.now().toFixed(0)); }catch(e){} return od.apply(this,a);};
const oc=AudioNode.prototype.connect;
AudioNode.prototype.connect=function(dst,...r){try{const c=this.context; if(isDest(dst)){ if(!c.__an){const an=c.createAnalyser(); an.fftSize=2048; c.__an=an; window.__an.push(an);} oc.call(this,c.__an); window.__dest.push(this);} }catch(e){window.__log.push('hookerr '+e)}
 return oc.call(this,dst,...r);};
window.__peak={rms:0,peak:0};
window.__levelNow=()=>window.__an.map(an=>{const b=new Float32Array(an.fftSize); an.getFloatTimeDomainData(b); let q=0,pk=0; for(const v of b){q+=v*v; pk=Math.max(pk,Math.abs(v));} return {rms:+Math.sqrt(q/b.length).toFixed(5),peak:+pk.toFixed(4)};});
setInterval(()=>{for(const l of window.__levelNow()){window.__peak.rms=Math.max(window.__peak.rms,l.rms);window.__peak.peak=Math.max(window.__peak.peak,l.peak);}},50);
window.__takePeak=()=>{const p=window.__peak;window.__peak={rms:0,peak:0};return p;};
window.__ctxStates=()=>window.__ctxs.map(c=>c.state);
window.__destInfo=()=>({destNodes:window.__dest.length,analysers:window.__an.length,disc:window.__disc});
})();"""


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
    try:
        for mode in ("desktop-click", "mobile-tap"):
            run_pass(websocket, mode)
    finally:
        server.terminate()
    print("PASS: web build boots, AudioContext running after input, non-zero output "
          "level after desktop click and mobile tap, Master stays connected, no page exceptions")


def run_pass(websocket, mode):
    profile = tempfile.mkdtemp(prefix="web-audio-smoke-")
    chrome = subprocess.Popen(
        ["google-chrome", "--headless=new", "--disable-gpu", "--no-sandbox",
         "--autoplay-policy=user-gesture-required",
         "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
         "--remote-debugging-port=%d" % CDP_PORT, "--user-data-dir=%s" % profile,
         "--window-size=1280,800", "about:blank"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        run_smoke(websocket, mode)
    finally:
        chrome.terminate()
        try:
            chrome.wait(timeout=10)
        except Exception:
            chrome.kill()
        shutil.rmtree(profile, ignore_errors=True)


def run_smoke(websocket, mode):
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

    mobile = mode == "mobile-tap"
    if mobile:
        send("Emulation.setDeviceMetricsOverride",
             {"width": 412, "height": 915, "deviceScaleFactor": 2.6, "mobile": True}, sid)
        send("Emulation.setTouchEmulationEnabled", {"enabled": True, "maxTouchPoints": 5}, sid)
        send("Emulation.setUserAgentOverride",
             {"userAgent": "Mozilla/5.0 (Linux; Android 16; SM-A366U) AppleWebKit/537.36 "
                           "(KHTML, like Gecko) Chrome/157.0.0.0 Mobile Safari/537.36"}, sid)

    send("Page.addScriptToEvaluateOnNewDocument", {"source": WRAP}, sid)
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

    drain(16)
    if not booted:
        fail("[%s] engine never printed its boot line" % mode)
    before = evaluate("window.__ctxStates ? window.__ctxStates() : null")
    boot_level = evaluate("window.__takePeak ? window.__takePeak() : null")
    print("[%s] AudioContext at boot: %s; peak since start: %s" % (mode, before, boot_level))

    if mobile:
        send("Input.dispatchTouchEvent", {"type": "touchStart", "touchPoints": [{"x": 206, "y": 450}]}, sid)
        time.sleep(0.08)
        send("Input.dispatchTouchEvent", {"type": "touchEnd", "touchPoints": []}, sid)
    else:
        send("Input.dispatchMouseEvent",
             {"type": "mousePressed", "x": 640, "y": 400, "button": "left", "buttons": 1, "clickCount": 1}, sid)
        send("Input.dispatchMouseEvent",
             {"type": "mouseReleased", "x": 640, "y": 400, "button": "left", "buttons": 0, "clickCount": 1}, sid)

    best = {"rms": 0.0, "peak": 0.0}
    for t in (1, 3, 6):
        drain(t if t == 1 else (2 if t == 3 else 3))
        lvl = evaluate("window.__takePeak ? window.__takePeak() : null") or {}
        best["rms"] = max(best["rms"], float(lvl.get("rms", 0) or 0))
        best["peak"] = max(best["peak"], float(lvl.get("peak", 0) or 0))
        print("[%s] after input +%ds: peak in window %s" % (mode, t, lvl))
    after = evaluate("window.__ctxStates ? window.__ctxStates() : null")
    info = evaluate("window.__destInfo ? window.__destInfo() : null") or {}
    print("[%s] AudioContext after input: %s; destination: %s" % (mode, after, info))
    ws.close()

    if exceptions:
        fail("[%s] page exceptions: %s" % (mode, exceptions[:2]))
    if not after or "running" not in after:
        fail("[%s] AudioContext did not reach running after first input" % mode)
    if not info or not info.get("analysers"):
        fail("[%s] no node connected to the AudioDestinationNode was observed" % mode)
    if info.get("disc"):
        fail("[%s] node feeding the destination was disconnected: %s" % (mode, info["disc"]))
    if best["peak"] <= 0.0 or best["rms"] <= 0.0:
        fail("[%s] output level stayed at zero after input (rms %.5f, peak %.4f)"
             % (mode, best["rms"], best["peak"]))
    print("[%s] PASS: non-zero output after input (max rms %.5f, max peak %.4f)"
          % (mode, best["rms"], best["peak"]))


if __name__ == "__main__":
    main()
