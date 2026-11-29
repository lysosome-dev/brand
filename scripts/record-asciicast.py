#!/usr/bin/env python3
"""Record real terminal sessions as an asciicast v2 file (https://docs.asciinema.org/manual/asciicast/v2/).

No dependencies beyond the standard library. Each step's command is shown being typed at a prompt, then run for
real in a pseudo-terminal; its output is recorded with the timing it really had. Nothing in the output is edited
except --rewrite (to hide the scratch path) and an optional cap on long idle gaps (--max-idle), which only shortens
waits and never changes a byte of output.

  record-asciicast.py --out demo.cast --cwd DIR --env HOME=DIR --rewrite DIR=/Users/dev \
      --step 'lysosome scan ~/code' [--step ...]

A step is typed exactly as it runs, and run with `sh -c` in --cwd, so `~` expands to the HOME given with --env.
"""
import argparse
import json
import os
import pty
import select
import struct
import subprocess
import sys
import time

try:
    import fcntl
    import termios
except ImportError:  # not on Windows
    sys.exit("record-asciicast.py needs a Unix pty")

PROMPT = "\x1b[38;2;255;77;126m❯\x1b[0m "  # stain red, from tokens.json color.stain


def run_in_pty(cmd, cwd, env, cols, rows):
    """Yield (seconds_since_start, bytes) for everything cmd writes to its terminal."""
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))
    p = subprocess.Popen(["sh", "-c", cmd], cwd=cwd, env=env, stdin=slave, stdout=slave, stderr=slave, close_fds=True)
    os.close(slave)
    t0 = time.monotonic()
    while True:
        r, _, _ = select.select([master], [], [], 0.05)
        if r:
            try:
                data = os.read(master, 65536)
            except OSError:  # EIO: the child closed the terminal
                data = b""
            if not data:
                break
            yield time.monotonic() - t0, data
        elif p.poll() is not None:
            # drain what is left, then stop
            r, _, _ = select.select([master], [], [], 0.1)
            if not r:
                break
    p.wait()
    os.close(master)
    if p.returncode != 0:
        sys.exit(f"step failed with exit status {p.returncode}: {cmd}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", required=True)
    ap.add_argument("--cwd", required=True)
    ap.add_argument("--step", action="append", required=True, help="command to type and run (repeatable)")
    ap.add_argument("--env", action="append", default=[], help="KEY=VALUE for the steps (repeatable)")
    ap.add_argument("--unset", action="append", default=[], help="env var to remove for the steps")
    ap.add_argument("--rewrite", action="append", default=[], help="FROM=TO replaced in the output (repeatable)")
    ap.add_argument("--cols", type=int, default=100)
    ap.add_argument("--rows", type=int, default=32)
    ap.add_argument("--title", default="lysosome demo")
    ap.add_argument("--type-ms", type=int, default=38, help="delay per typed character")
    ap.add_argument("--pause", type=float, default=1.6, help="seconds to hold after each step's output")
    ap.add_argument("--max-idle", type=float, default=0.8, help="cap on gaps inside a step's output (seconds)")
    a = ap.parse_args()

    env = dict(os.environ)
    for k in a.unset:
        env.pop(k, None)
    for kv in a.env:
        k, _, v = kv.partition("=")
        env[k] = v
    env.update(COLUMNS=str(a.cols), LINES=str(a.rows))
    rewrites = [tuple(r.split("=", 1)) for r in a.rewrite]

    # A rewrite target can straddle two reads, so hold back enough of the tail to finish matching it.
    hold = max([len(frm) for frm, _ in rewrites] + [2]) - 1

    def clean(text):
        for frm, to in rewrites:
            text = text.replace(frm, to)
        return text.replace("\r\n", "\n").replace("\n", "\r\n")

    events = []
    t = 0.4
    events.append([round(t, 4), "o", PROMPT])
    for step in a.step:
        for ch in step:
            t += a.type_ms / 1000
            events.append([round(t, 4), "o", ch])
        t += 0.45
        events.append([round(t, 4), "o", "\r\n"])
        last = 0.0
        buf = b""
        pending = ""
        for dt, data in run_in_pty(step, a.cwd, env, a.cols, a.rows):
            t += min(dt - last, a.max_idle)
            last = dt
            buf += data
            try:  # never split a UTF-8 sequence across events
                pending += buf.decode("utf-8")
                buf = b""
            except UnicodeDecodeError:
                continue
            for frm, to in rewrites:
                pending = pending.replace(frm, to)
            if len(pending) > hold:
                events.append([round(t, 4), "o", clean(pending[:-hold])])
                pending = pending[-hold:]
        pending += buf.decode("utf-8", "replace")
        if pending:
            events.append([round(t, 4), "o", clean(pending)])
        t += a.pause
        events.append([round(t, 4), "o", PROMPT])
    t += 1.0
    events.append([round(t, 4), "o", ""])

    # The recording gets published: refuse to write it if a rewritten path survived anywhere.
    full = "".join(e[2] for e in events)
    for frm, _ in rewrites:
        if frm in full:
            sys.exit(f"refusing to write {a.out}: output still contains {frm!r}")

    header = {
        "version": 2,
        "width": a.cols,
        "height": a.rows,
        "timestamp": int(time.time()),
        "title": a.title,
        "env": {"SHELL": "/bin/zsh", "TERM": env.get("TERM", "xterm-256color")},
    }
    with open(a.out, "w", encoding="utf-8") as f:
        f.write(json.dumps(header) + "\n")
        for e in events:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    print(f"{a.out}: {len(events)} events, {t:.1f} s", file=sys.stderr)


if __name__ == "__main__":
    main()
