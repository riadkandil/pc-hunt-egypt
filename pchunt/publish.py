"""The site moved to Cloudflare Pages (https://pc-hunt-egypt.pages.dev, deployed by deploy_pages.ps1): GitHub Pages
served the offer files at ~20-40 KB/s from Egypt, so the page stayed empty for minutes.

This script force-pushes a small redirect page as the only commit of the gh-pages branch of this folder's `origin`,
so old links (https://riadkandil.github.io/pc-hunt-egypt/...) forward to the new address, keeping search and hash.

    python -X utf8 -m pchunt.publish
"""
import shutil
import tempfile
from datetime import datetime
from pathlib import Path

from .db import ROOT

NEW_URL = "https://pc-hunt-egypt.pages.dev/"
PAGE = """<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>PC Hunt Egypt has moved</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="canonical" href="{url}">
<meta http-equiv="refresh" content="0; url={url}">
<script>location.replace("{url}" + location.search + location.hash);</script>
<style>body{{font:16px system-ui,sans-serif;margin:3rem 1rem;text-align:center}}</style></head>
<body><p>PC Hunt Egypt has moved to <a href="{url}">{url}</a></p></body></html>
"""


def git(*args):
    import subprocess
    p = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    if p.returncode:
        raise RuntimeError(f"git {' '.join(args[:4])}: {p.stderr.strip()}")
    return p.stdout.strip()


def publish_redirect():
    remote = git("remote", "get-url", "origin")
    tmp = Path(tempfile.mkdtemp(prefix="pchunt-redirect-"))
    try:
        work, gdir = tmp / "site", tmp / "git"
        work.mkdir()
        page = PAGE.format(url=NEW_URL)
        for name in ("index.html", "404.html"):
            (work / name).write_text(page, encoding="utf-8")
        (work / ".nojekyll").write_text("")
        tree = ["--git-dir", str(gdir), "--work-tree", str(work)]
        git("--git-dir", str(gdir), "init", "-q", "-b", "gh-pages")
        git(*tree, "add", "-A")
        git(*tree, "commit", "-q", "-m", f"Moved to {NEW_URL} ({datetime.now():%Y-%m-%d})")
        git(*tree, "push", "-q", "--force", remote, "gh-pages")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print(f"pushed a redirect to {NEW_URL} as {remote} gh-pages", flush=True)


if __name__ == "__main__":
    publish_redirect()
