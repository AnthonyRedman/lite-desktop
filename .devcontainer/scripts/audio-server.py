#!/usr/bin/env python3
"""Tiny low-latency audio streamer: PulseAudio monitor -> Opus/Ogg over HTTP (port 4902).
ffmpeg only runs while a browser tab is listening."""
import os, subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PAGE = b"""<!doctype html><meta charset=utf-8><title>Desktop audio</title>
<body style="font-family:sans-serif;background:#1e2226;color:#ddd;text-align:center;padding-top:20vh">
<h2>Desktop audio</h2><button id=b style="font-size:22px;padding:14px 28px">Enable audio</button>
<p id=s></p><audio id=a></audio>
<script>
const a=document.getElementById('a'),s=document.getElementById('s');
document.getElementById('b').onclick=()=>{a.src='/stream?'+Date.now();a.play();s.textContent='Playing. Keep this tab open.'};
setInterval(()=>{if(a.buffered.length){const e=a.buffered.end(a.buffered.length-1);if(e-a.currentTime>0.8)a.currentTime=e-0.15}},1000);
</script>"""

CMD = ["ffmpeg","-loglevel","quiet","-fflags","nobuffer","-flags","low_delay","-f","pulse","-i","desk.monitor",
       "-ac","2","-ar","24000","-c:a","libopus","-b:a","48k","-application","lowdelay","-frame_duration","10",
       "-vbr","off","-page_duration","20000","-flush_packets","1","-f","ogg","pipe:1"]

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path.startswith("/stream"):
            self.send_response(200)
            self.send_header("Content-Type", "audio/ogg")
            self.send_header("Cache-Control", "no-store")
            self.send_header("X-Accel-Buffering", "no")
            self.end_headers()
            p = subprocess.Popen(CMD, stdout=subprocess.PIPE, stdin=subprocess.DEVNULL)
            try:
                while True:
                    d = os.read(p.stdout.fileno(), 4096)
                    if not d: break
                    self.wfile.write(d); self.wfile.flush()
            except Exception: pass
            finally: p.kill()
        else:
            self.send_response(200); self.send_header("Content-Type", "text/html"); self.end_headers()
            self.wfile.write(PAGE)

class S(ThreadingHTTPServer): daemon_threads = True
S(("0.0.0.0", 4902), H).serve_forever()
