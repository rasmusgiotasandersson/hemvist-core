#!/usr/bin/env python3
"""Move projects made from this repo onto its current core layout, or point them at this repo's current address:
    uv run migrate_core.py [--dry-run] [--theirs] [--url ADDRESS] PROJECT...

A project with an older layout (.soredia/, or .template/ and .template-source) gets one commit that moves its core to
.hemvist/, brings it to this repo's latest version as a three-way patch (so its own edits there are kept), records the
upstream in .hemvist/upstream, and updates what names the old folder: the agent files and other markdown, the generated
context in AGENTS.md, the .claude/commands link and the hook path. A .template/ project's old `template` remote goes;
update.py adds the new `upstream` one when first run. A project made before projects recorded their version gets the
version its .template/ is closest to. Where the project's own edits to the old core conflict, nothing is committed;
--theirs takes this repo's core as it is instead, dropping those edits, so list them first
(git diff BASE:.soredia HEAD:.soredia, or .template).

A project already on .hemvist/ whose upstream address differs from ADDRESS gets one commit that changes only that,
which is how projects follow this repo when it moves or is renamed.

ADDRESS defaults to this repo's own path. The commit is built in a separate worktree and then fast-forwarded, so
uncommitted work in a project is never touched; a project whose files in the way are uncommitted is skipped, with
the reason. Standard library only.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
CORE, PIN = ".hemvist", ".hemvist/upstream"
# Each older layout: its core folder, where it recorded its upstream, and the git config key holding the commit there.
LAYOUTS = {".template": (".template-source", "template.commit"), ".soredia": (".soredia/upstream", "upstream.commit")}
OLD = OLD_PIN = OLD_KEY = None   # set per project by use_layout
JUNK = {".DS_Store", "Thumbs.db", "desktop.ini", "__pycache__"}
MARK = "refs/hemvist/migrate"
AGENT_FILES = {"AGENTS.md", "CLAUDE.md", "GEMINI.md", ".github/copilot-instructions.md", ".cursor/rules/agents.mdc"}
PHRASES = [   # the old skeleton's wording, which named the core "the template"
    ("live in the template folder:", "live in the core:"),
    ("live in the template subtree:", "live in the core:"),
    ("add to the template's.", "add to the core's."),
    ("The template keeps that file's generated context", "The core keeps that file's generated context"),
]


class Skip(Exception):
    pass


def use_layout(old):
    global OLD, OLD_PIN, OLD_KEY
    OLD = old
    OLD_PIN, OLD_KEY = LAYOUTS[old]


def git(*args, cwd, check=True, input=None):
    r = subprocess.run(["git", *args], cwd=cwd, input=input, capture_output=True)
    if check and r.returncode:
        raise Skip(f"git {' '.join(args[:3])} failed: {r.stderr.decode(errors='replace').strip()}")
    return r.stdout.decode(errors="replace")


def ok(*args, cwd):
    return subprocess.run(["git", *args], cwd=cwd, capture_output=True).returncode == 0


def dirty(proj, *paths):
    return [l[3:] for l in git("status", "--porcelain", "--", *paths, cwd=proj).splitlines() if l]


def base_of(proj):
    """The upstream commit the project's .template/ came from: its record, or else the closest one in the history."""
    pin = proj / OLD_PIN
    if pin.exists():
        c = git("config", "-f", str(pin), OLD_KEY, cwd=proj, check=False).strip()
        if c and ok("cat-file", "-e", f"{c}^{{commit}}", cwd=proj):
            return c, "recorded"
        raise Skip(f"its recorded version {c[:7] or '(none)'} is not in this repo's history")
    best = None
    for c in git("log", "--format=%H", MARK, "--", OLD, cwd=proj).split():
        if not ok("cat-file", "-e", f"{c}:{OLD}", cwd=proj):   # the commits that removed it
            continue
        stat = git("diff", "--numstat", f"{c}:{OLD}", f"HEAD:{OLD}", cwd=proj, check=False)
        size = sum(int(a) + int(b) for a, b, *_ in (l.split("\t") for l in stat.splitlines()) if a.isdigit() and b.isdigit())
        if best is None or size < best[1]:
            best = (c, size)
    if not best:
        raise Skip(f"none of this repo's versions has a {OLD}/ to compare with")
    return best[0], f"closest match, {best[1]} lines apart"


def rewrite(text):
    text = text.replace(OLD_PIN, PIN).replace(f"{OLD}/", f"{CORE}/").replace(f"refs/{OLD[1:]}/", f"refs/{CORE[1:]}/")
    for a, b in PHRASES:
        text = text.replace(a, b)
    return text


def migrate(proj, url, dry, theirs):
    head = git("rev-parse", "HEAD", cwd=proj).strip()
    if ok("merge-base", "--is-ancestor", "HEAD", MARK, cwd=proj) and (proj / "new_project.py").exists():
        raise Skip("it is a clone of this repo with no work of its own, not a project: make it a project or delete it")
    base, how = base_of(proj)
    new = git("rev-parse", MARK, cwd=proj).strip()
    if dirty(proj, OLD, OLD_PIN):
        raise Skip(f"{OLD}/ has uncommitted changes")
    if git("diff", "--cached", "--name-only", cwd=proj).strip():
        raise Skip("something is staged; commit or unstage it first")
    print(f"  from {base[:7]} ({how}) to {new[:7]}")

    wt = Path(tempfile.mkdtemp()) / "wt"
    git("worktree", "add", "-q", "--detach", str(wt), "HEAD", cwd=proj)
    try:
        if theirs:
            git("rm", "-rq", OLD, cwd=wt)
            git("checkout", new, "--", CORE, cwd=wt)
        else:
            git("mv", OLD, CORE, cwd=wt)
            patch = git("diff", "--binary", f"{base}:{OLD}", f"{new}:{CORE}", cwd=proj)
            if patch.strip():
                r = subprocess.run(["git", "apply", "--3way", "--index", f"--directory={CORE}"], cwd=wt, input=patch.encode(), capture_output=True)
                if r.returncode:
                    bad = [l[2:] for l in git("status", "--porcelain", cwd=wt).splitlines() if l[:2] in ("UU", "AA", "DU", "UD")]
                    errs = [l for l in r.stderr.decode(errors="replace").splitlines() if l.startswith("error:")]
                    raise Skip(f"this repo's changes conflict with the project's own edits to {OLD}/ in "
                               f"{', '.join(bad + [e.split(':')[1].strip() for e in errs if e.count(':') >= 2]) or 'some files'}; "
                               f"see them with: git diff {base[:7]}:{OLD} HEAD:{OLD}")
        if (wt / OLD_PIN).exists():
            git("rm", "-q", OLD_PIN, cwd=wt)
        git("config", "-f", str(wt / PIN), "upstream.url", url, cwd=wt)
        git("config", "-f", str(wt / PIN), "upstream.commit", new, cwd=wt)
        git("add", PIN, cwd=wt)

        changed, held = [], []
        for rel in git("ls-files", cwd=wt).splitlines():
            if rel.startswith(f"{CORE}/") or not (rel in AGENT_FILES or rel.endswith(".md")):
                continue
            f = wt / rel
            if f.is_symlink() or not f.is_file():
                continue
            text = f.read_text(encoding="utf-8", errors="surrogateescape")
            if OLD not in text:
                continue
            if dirty(proj, rel):
                held.append(rel)
                continue
            f.write_text(rewrite(text), encoding="utf-8", errors="surrogateescape")
            changed.append(rel)
        link = wt / ".claude" / "commands"
        if link.is_symlink() or link.exists():
            if link.is_symlink():
                link.unlink()
            else:
                shutil.rmtree(link)
            os.symlink(os.path.join("..", CORE, "commands"), link, target_is_directory=True)
            changed.append(".claude/commands")
        agents = wt / "AGENTS.md"
        if agents.is_file() and "<!-- BEGIN GENERATED AGENT CONTEXT -->" in agents.read_text(encoding="utf-8"):
            subprocess.run([sys.executable, str(wt / CORE / "scripts" / "sync_agent_context.py")], cwd=wt, check=True, capture_output=True)
        git("add", "-A", "--", ".", f":(exclude){CORE}", cwd=wt)
        for rel in held:
            print(f"  left {rel} as it is: it has uncommitted changes; replace {OLD}/ with {CORE}/ in it yourself")
        print(f"  rewrote: {', '.join(sorted(set(changed))) or 'nothing outside the core'}")
        if dry:
            print("  (dry run: nothing committed)")
            return
        git("commit", "-q", "--no-verify", "-m", f"Move the core to {CORE}/, at upstream {new[:7]}\n\n"
            f"{OLD}/ becomes {CORE}/ and takes the upstream's latest version, from {base[:7]}"
            f"{' (its own edits to ' + OLD + '/ replaced)' if theirs else ''}. Its upstream is recorded in\n"
            f"{PIN} instead of {OLD_PIN}, and what named the old folder names the new one.", cwd=wt)
        commit = git("rev-parse", "HEAD", cwd=wt).strip()
    finally:
        subprocess.run(["git", "worktree", "remove", "--force", str(wt)], cwd=proj, capture_output=True)

    if git("rev-parse", "HEAD", cwd=proj).strip() != head:
        raise Skip("the project moved on while it was being migrated; run this again")
    if git("symbolic-ref", "-q", "HEAD", cwd=proj, check=False).strip():
        git("merge", "-q", "--ff-only", commit, cwd=proj)
    else:
        git("checkout", "-q", commit, cwd=proj)
    left = proj / OLD   # what git does not track: caches and the like
    if left.is_dir():
        if all(p.name in JUNK or any(part in JUNK for part in p.relative_to(left).parts) for p in left.rglob("*") if not p.is_dir()):
            shutil.rmtree(left)
        else:
            print(f"  {OLD}/ still holds files git does not track; look through them and delete the folder")
    if git("config", "core.hooksPath", cwd=proj, check=False).strip() == f"{OLD}/githooks":
        git("config", "core.hooksPath", f"{CORE}/githooks", cwd=proj)
    if OLD == ".template" and ok("remote", "get-url", "template", cwd=proj):
        git("remote", "remove", "template", cwd=proj)
    for ref in git("for-each-ref", "--format=%(refname)", "refs/template-tags", "refs/template", "refs/soredia", cwd=proj).split():
        if ref == "refs/template/contributed":
            git("update-ref", "refs/upstream/contributed", ref, cwd=proj)
        git("update-ref", "-d", ref, cwd=proj)
    follow_remote(proj, url)
    print(f"  committed {commit[:7]}")


def follow_remote(proj, url):
    """The fetch-only `upstream` remote update.py set up follows the recorded address; one the person set up is left alone."""
    if ok("remote", "get-url", "upstream", cwd=proj) and git("config", "remote.upstream.pushurl", cwd=proj, check=False).strip() == "DISABLED" \
            and git("remote", "get-url", "upstream", cwd=proj).strip() != url:
        git("remote", "set-url", "upstream", url, cwd=proj)
        git("remote", "set-url", "--push", "upstream", "DISABLED", cwd=proj)
        print(f"  upstream remote now fetches from {url}")


def repoint(proj, url, dry):
    old = git("config", "-f", str(proj / PIN), "upstream.url", cwd=proj, check=False).strip()
    if old == url:
        print("  already points here")
        if not dry:
            follow_remote(proj, url)
        return
    if dirty(proj, PIN):
        raise Skip(f"{PIN} has uncommitted changes")
    print(f"  upstream {old or '(none)'} -> {url}")
    if dry:
        print("  (dry run: nothing committed)")
        return
    git("config", "-f", str(proj / PIN), "upstream.url", url, cwd=proj)
    git("commit", "-q", "--no-verify", "-m", f"Point the core's upstream at {url}", "--", PIN, cwd=proj)
    follow_remote(proj, url)
    print(f"  committed {git('rev-parse', '--short', 'HEAD', cwd=proj).strip()}")


def main(argv):
    dry, theirs = "--dry-run" in argv, "--theirs" in argv
    argv = [a for a in argv if a not in ("--dry-run", "--theirs")]
    url = str(HERE)
    if "--url" in argv:
        i = argv.index("--url")
        url = argv[i + 1]
        del argv[i:i + 2]
    if not argv or any(a.startswith("-") for a in argv):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    failed = 0
    for a in argv:
        proj = Path(a).expanduser().resolve()
        print(f"{proj}:")
        try:
            if not (proj / ".git").exists():
                raise Skip("not a git repository")
            if proj == HERE:
                raise Skip("this is the upstream itself")
            olds = [o for o in LAYOUTS if (proj / o).is_dir()]
            if (proj / CORE).is_dir() and not olds:
                repoint(proj, url, dry)
                continue
            if not olds:
                raise Skip(f"it has none of {', '.join(o + '/' for o in LAYOUTS)} or {CORE}/")
            if len(olds) > 1:
                raise Skip(f"it has both {olds[0]}/ and {olds[1]}/; remove the stale one first")
            use_layout(olds[0])
            git("fetch", "-q", "--no-tags", "--no-write-fetch-head", str(HERE), f"+HEAD:{MARK}", cwd=proj)
            try:
                migrate(proj, url, dry, theirs)
            finally:
                subprocess.run(["git", "update-ref", "-d", MARK], cwd=proj, capture_output=True)
        except Skip as e:
            failed += 1
            print(f"  skipped: {e}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
