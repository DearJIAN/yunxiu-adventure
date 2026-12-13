"""Isolated desktop checks for the HTML game. Does not use the player's origin."""

from pathlib import Path
import subprocess
import sys

import smoke


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def main():
    subprocess.run(["node", "--test", str(HERE / "launcher.cjs")], cwd=ROOT, check=True)
    smoke.main()
    sys.stdout.flush()
    command = ["node", str(ROOT / "start.cjs"), "--no-open", "--port=0"]
    with subprocess.Popen(command, cwd=ROOT, stdout=subprocess.PIPE,
                          text=True, encoding="utf-8") as server:
        try:
            url = server.stdout.readline().strip()
            if not url.startswith("http://127.0.0.1:"):
                raise RuntimeError("Unable to start the isolated game server")
            for spec in ("album27.py", "market28.py"):
                subprocess.run([sys.executable, "-X", "utf8", str(HERE / spec), url],
                               cwd=ROOT, check=True)
        finally:
            server.terminate()
    print("PASS HTML desktop (launcher, smoke, album27, market28)")


if __name__ == "__main__":
    main()
