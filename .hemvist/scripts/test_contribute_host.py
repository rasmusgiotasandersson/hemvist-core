#!/usr/bin/env python3
"""Run with: uv run .hemvist/scripts/test_contribute_host.py

Which kind of host an upstream address is on, as contribute.py reads it: GitHub, GitLab, Forgejo (Codeberg, Gitea), or anything else."""
import importlib.util
import os
import sys
import unittest
from pathlib import Path

CORE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(CORE))
spec = importlib.util.spec_from_file_location("contribute", CORE / "contribute.py")
contribute = importlib.util.module_from_spec(spec)
spec.loader.exec_module(contribute)


class TestHostKind(unittest.TestCase):
    def setUp(self):
        os.environ.pop("HEMVIST_HOST", None)

    def test_kinds(self):
        for url, kind in [("https://github.com/a/b", "github"), ("git@github.com:a/b.git", "github"), ("https://gitlab.com/a/b", "gitlab"),
                          ("ssh://git@gitlab.example.org/a/b.git", "gitlab"), ("https://codeberg.org/a/b", "forgejo"), ("https://git.gitea.example/a/b", "forgejo"),
                          ("https://git.example.org/a/b", "git"), ("/Users/someone/core", "git"), ("/tmp/github.com/owner/core.git", "git")]:
            self.assertEqual(contribute.host_kind(url), kind, url)

    def test_the_host_can_be_named(self):
        os.environ["HEMVIST_HOST"] = "gitlab"
        self.assertEqual(contribute.host_kind("https://git.example.org/a/b"), "gitlab")

    def test_repo_path(self):
        self.assertEqual(contribute.repo_path("https://codeberg.org/a/b.git"), "a/b")
        self.assertEqual(contribute.repo_path("git@gitlab.com:group/sub/b.git"), "group/sub/b")


if __name__ == "__main__":
    unittest.main(argv=[sys.argv[0]], verbosity=0)
