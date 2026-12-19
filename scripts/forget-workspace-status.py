import base64
import json
import os
import subprocess
import sys
from pathlib import Path

if sys.platform != "darwin":
    sys.exit("Run this cleanup on macOS.")

app = Path.home() / "Applications/Workspace Status.app"
prefs = Path.home() / "Library/Preferences/local.WorkspaceStatus.plist"
if os.path.lexists(app):
    sys.exit("Workspace Status still exists. No records removed.")

bucket = ["--bucket", "entryState"]
entries = json.loads(subprocess.check_output(["chezmoi", "state", "get-bucket", *bucket]))
executable = str(app / "Contents/MacOS/WorkspaceStatus")
legacy_digest = "b6d385ec28ff5587d0dc28636f86798360752cbdb746b906894b2f46c304d02e"
if executable in entries and entries[executable].get("contentsSHA256") != legacy_digest:
    sys.exit("The recorded executable differs from Workspace Status 1.2.1.")

cache = subprocess.check_output(["chezmoi", "execute-template", "{{ .chezmoi.cacheDir }}"], text=True)
release = (
    b"https://release-assets.githubusercontent.com/github-production-release-asset/"
    b"1402989615/52c95c7c-5b35-4521-8a4a-d114b7e77564?"
)
http = Path(cache) / "httpcache"
if http.is_dir() and not http.is_symlink():
    for folder, _, files, fd in os.fwalk(http):
        prefix = "".join(Path(folder).relative_to(http).parts)
        for name in files:
            try:
                url = base64.urlsafe_b64decode(prefix + name + "===")
            except ValueError:
                continue
            if url.startswith(release) and b"WorkspaceStatus-1.2.1-macOS-arm64.zip" in url:
                os.unlink(name, dir_fd=fd)

for key in entries:
    removed_prefs = key == str(prefs) and not os.path.lexists(prefs)
    if removed_prefs or key == str(app) or key.startswith(str(app) + "/"):
        subprocess.run(["chezmoi", "state", "delete", *bucket, "--key", key], check=True)
