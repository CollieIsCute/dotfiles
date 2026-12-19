import hashlib
import os
import plistlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

if len(sys.argv) != 2:
    sys.exit("Usage: python3 scripts/test-workspace-status.py WorkspaceStatus-1.2.1-macOS-arm64.zip")
archive = Path(sys.argv[1]).resolve()
digest = "542d485753ada900fbafb261758800a5d6e71db8d10be0335a1cc67474e9270e"
if hashlib.sha256(archive.read_bytes()).hexdigest() != digest:
    sys.exit("Expected the Workspace Status 1.2.1 release archive")
if sys.platform != "darwin":
    sys.exit("Run this check on macOS")

source = Path(__file__).resolve().parents[1] / "home"
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp).resolve()
    home = root / "home"
    app = home / "Applications/Workspace Status.app"
    cache = home / ".cache/chezmoi"
    download = cache / "external/0ab5eadc07f0b3ea2f1b278273265508f5e26548d0a23c42620e19ce11c37d2f"
    prefs = home / "Library/Preferences/local.WorkspaceStatus.plist"
    src = root / "src"
    bin_dir = root / "bin"
    for directory in (app.parent, download.parent, prefs.parent, home / ".Trash", src / ".chezmoiscripts", bin_dir):
        directory.mkdir(parents=True)
    shutil.copy(source / ".chezmoiremove", src)
    for script in (source / ".chezmoiscripts").glob("run_once_before_*-remove-workspace-status.sh.tmpl"):
        shutil.copy(script, src / ".chezmoiscripts")

    for name, command in {
        "osascript": 'cat >/dev/null; exit "${OSA_STATUS:-0}"',
        "tccutil": 'test "$*" = "reset Accessibility local.WorkspaceStatus"',
        "defaults": 'test "$*" = "delete local.WorkspaceStatus" && rm "$HOME/Library/Preferences/local.WorkspaceStatus.plist"',
        "getconf": 'echo "$HOME/cache/"',
    }.items():
        stub = bin_dir / name
        stub.write_text(f'#!/bin/sh\necho "$0 $*" >> "$HOME/calls"\n{command}\n')
        stub.chmod(0o755)
    config = root / "config.toml"
    config.touch()
    env = {"HOME": str(home), "PATH": f"{bin_dir}:/usr/bin:/bin:/usr/sbin:/sbin", "TMPDIR": tmp}

    def apply(status="0", state="state.boltdb", source=src):
        return subprocess.run(
            [shutil.which("chezmoi"), "-S", source, "-D", home, "-c", config, "--cache", cache,
             "--persistent-state", root / state, "apply"],
            cwd=home, env=dict(env, OSA_STATUS=status),
        )

    def install():
        subprocess.run(["unzip", "-qo", archive, "-d", app.parent], check=True)
        shutil.copy(archive, download)
        prefs.write_bytes(plistlib.dumps({
            "compactViewEnabled": True, "dockBadgesEnabled": False, "menuBarPosition": "system",
        }))

    install()
    apply(state="unmanaged.boltdb").check_returncode()
    assert app.exists() and prefs.exists() and not (home / "calls").exists()

    legacy = root / "old"
    binary = Path("Applications/Workspace Status.app/Contents/MacOS/WorkspaceStatus")
    target = legacy / binary.parent / "executable_WorkspaceStatus"
    target.parent.mkdir(parents=True)
    shutil.copy(home / binary, target)
    for state in ("manual.boltdb", "changed.boltdb", "state.boltdb", "removed.boltdb"):
        apply(state=state, source=legacy).check_returncode()

    app.rename(root / "removed.app")
    apply(state="removed.boltdb").check_returncode()
    assert not prefs.exists() and not download.exists()
    assert "osascript" not in (home / "calls").read_text()
    (home / "calls").unlink()
    install()
    download.unlink()
    apply(state="manual.boltdb").check_returncode()
    assert app.exists() and not (home / "calls").exists()
    shutil.copy(archive, download)
    (app / "Contents/MacOS/WorkspaceStatus").write_text("different build")
    apply(state="changed.boltdb").check_returncode()
    assert app.exists() and prefs.exists() and not (home / "calls").exists()
    install()
    if apply("1").returncode == 0:
        sys.exit("FAIL: migration did not report a login item failure")
    assert app.exists() and prefs.exists() and download.exists()
    apply().check_returncode()
    assert not app.exists() and not prefs.exists() and not download.exists()
    assert list((home / ".Trash").rglob("Workspace Status.app"))
    print("PASS: legacy app removed")
    calls = (home / "calls").read_text()
    install()
    apply().check_returncode()
    assert app.exists() and prefs.exists() and download.exists()
    assert (home / "calls").read_text() == calls
    print("PASS: reinstall survives second apply")
