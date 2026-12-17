#!/usr/bin/env python3
"""Turn a fresh clone of this repo into a project:
    git clone <address of this repo> my-project
    cd my-project
    uv run new_project.py

The project gets a new git history of its own, with .hemvist/ (the core: the reusable parts, pinned at the version
you cloned, with this repo as its upstream) and the project's starter files. The upstream's history is fetched into the
same repo as a separate remote, so it never appears in the project's own log. Later versions are taken only with
.hemvist/update.py. Standard library only. Open the project in the desktop app, or work in it with any agent or editor.
"""
import io
import os
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / ".hemvist"))
from lib import CORE, SOURCE_FILE, die, ensure_remote, git, need_uv, source_set   # noqa: E402


def main(argv):
    if argv:
        die("Usage: uv run new_project.py   (run it inside a fresh clone of the upstream)")
    C = HERE

    # What is needed first. Nothing is installed for you: each has a guide for every operating system.
    if not shutil.which("git"):
        die("git is missing. Install it by following https://git-scm.com/downloads (it lists each OS), then run this again.")
    need_uv()
    if not any(shutil.which(a) for a in ("claude", "codex", "opencode")):
        print("Note: no AI coding agent found (looked for claude, codex, opencode). Install one that reads AGENTS.md before you start,\n"
              "for example Claude Code: https://claude.com/claude-code\n")

    # Only a fresh clone is turned into a project: this replaces the folder's contents and history.
    if not (C / CORE / "skeleton").is_dir() or not (C / "new_project.py").is_file():
        die("Run this inside a clone of the upstream.")
    if (C / SOURCE_FILE).exists():
        die("This folder is already a project.")
    upstream = git("remote", "get-url", "origin", cwd=C, check=False).strip()
    if not upstream:
        die("No 'origin' remote: clone the upstream first (git clone <address> my-project).")
    if Path(upstream).resolve() == C:
        die("This is the upstream's own repository, not a clone of it. Clone it first (git clone <address> my-project).")
    if git("status", "--porcelain", cwd=C).strip():
        die("This clone has uncommitted changes; commit or discard them first.")
    if git("log", "--oneline", "HEAD", "--not", "--remotes", cwd=C).strip():
        die("This clone has commits that exist nowhere else; push them first.")

    sha = git("rev-parse", "HEAD", cwd=C).strip()
    short = git("rev-parse", "--short", sha, cwd=C).strip()
    print(f"This turns {C} into a project named {C.name}, using core version {short}.")
    print(f"The clone's git history is replaced by a new one. Updates will come from {upstream}.")
    try:
        answer = input("Continue? [y/N] ")
    except EOFError:
        answer = ""
    if answer.strip().lower() not in ("y", "yes"):
        die("Nothing changed.")

    # Build the project beside the clone, then swap it in.
    tmp = Path(tempfile.mkdtemp())
    P = tmp / C.name
    git("init", "-q", str(P))
    archive = subprocess.run(["git", "archive", sha, CORE], cwd=C, capture_output=True, check=True).stdout
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        tar.extractall(P, **({"filter": "data"} if hasattr(tarfile, "data_filter") else {}))
    source_set("url", upstream, P)
    source_set("commit", sha, P)
    # The environment uv made for this clone is about to be replaced, so the new project must not inherit it.
    env = {k: v for k, v in os.environ.items() if k != "VIRTUAL_ENV"}
    subprocess.run([sys.executable, str(P / CORE / "bootstrap.py")], cwd=P, check=True, stdout=subprocess.DEVNULL, env=env)
    ensure_remote(P)   # fetches the upstream's history as upstream/*, kept out of the project's log
    git("add", "-A", cwd=P)
    git("commit", "-q", "--no-verify", "-m", f"Start project from upstream {short}", cwd=P)

    old = tmp / "old"
    old.mkdir()
    for item in list(C.iterdir()):
        shutil.move(str(item), str(old / item.name))
    for item in list(P.iterdir()):
        shutil.move(str(item), str(C / item.name))

    print(f"Created the project in {C}. Open it in the desktop app, or start your AI coding agent in that folder and say hello to begin.")

if __name__ == "__main__":
    main(sys.argv[1:])
