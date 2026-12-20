# Collie's Dotfiles

## Install

On macOS, Arch Linux, or Ubuntu:

```bash
chezmoi init --apply collieiscute -v
```

Apply local configuration changes:

```bash
chezmoi apply -v
```

### Windows + Arch WSL 2

From a normal PowerShell terminal (with GitHub SSH access already configured):

```powershell
chezmoi init --ssh --apply collieiscute -v
```

This installs Windows dotfiles and Arch on WSL 2. An existing default WSL
distribution must be Arch on WSL 2, with a normal user able to run `sudo`.
Enter the Linux password when prompted. If Windows requests administrator
approval or a reboot, complete it and rerun the same command.

Update both environments from Windows with `chezmoi apply -v`.

Optional: set `CHEZMOI_WSL_USER` to choose the initial Linux username.
For unattended installs, set `CHEZMOI_WSL_PASSWORD`; do not store a real password
in your profile or repo.

To apply only inside WSL:

```sh
chezmoi --source /mnt/c/Users/<user>/.local/share/chezmoi apply
```

## Theme

Change the wallpaper and colors on Linux / macOS, or generate colors on Windows:

```bash
chezmoi theme IMAGE
```

## Menu bar (macOS)

AeroSpace displays workspaces in the menu bar with `i3Ordered`.
Choose which apps to show in **System Settings > Menu Bar**.
Hold Command and drag an icon to move it.

## Sunshine (Hyprland)

Use the [Sunshine user service](https://docs.lizardbyte.dev/projects/sunshine/latest/md_docs_2getting__started.html) after logging into Hyprland.
An SSH login alone does not start a local desktop. Noctalia runs inside Hyprland.
If an old system service already runs Sunshine at boot, stop and disable it first.
Run these commands as the desktop user.

```sh
systemctl --user enable --now app-dev.lizardbyte.app.Sunshine.service
journalctl --user -b -u app-dev.lizardbyte.app.Sunshine.service
```

Check for a display and a working encoder before pairing Moonlight.
If the portal waits for a local screen selection, [`capture = wlr`](https://docs.lizardbyte.dev/projects/sunshine/master/md_docs_2configuration.html#capture)
in `~/.config/sunshine/sunshine.conf` selects the Hyprland screencopy interface. Restart the user service after editing.

## Dropbox (Linux)

- On a new machine with `dropbox-cli` installed, run `env -u DISPLAY -u WAYLAND_DISPLAY dropbox-cli start` and open the printed URL.
- Keep `dropbox.service` and `dropbox@USER.service` disabled when using Hyprland's Dropbox startup.

## Noctalia (Linux)

- Run `chezmoi apply` after changing the monitor layout.
- If widget edits in Noctalia's GUI override your dotfiles, remove `[desktop_widgets]` and `[lockscreen_widgets]` from `~/.local/state/noctalia/settings.toml`, or copy those choices into your template before applying.
- Enable live wallpapers through Noctalia's **W Engine** bar widget.

### Greeter setup (Arch)

- Apply the dotfiles to configure greetd + Noctalia Greeter, then reboot.
- If Noctalia Greeter shows a black screen, switch to a TTY with `Ctrl+Alt+F2` and check:

  ```bash
  sudo journalctl -u greetd.service -b
  ```

- If TTY switching does not work, boot with `systemd.unit=multi-user.target` from GRUB to reach a console.

## Keymappings

`$SUPER` = Windows / Cmd key. `$ALT` = Option / Meta. `$CTRL` = Control.

### Record a region

Press `Alt+Shift+P` on Linux and Windows or `Option+Shift+P` on macOS.
Press `Esc` to cancel before recording. On Linux and macOS, omit `Shift` to copy a screenshot instead.

| Platform | Start | Stop | Default folder |
|---|---|---|---|
| Hyprland with Noctalia | Drag the rectangle. Recording starts when you release. | Press `Alt+Shift+P` again. | `~/Videos/Recordings` |
| [macOS](https://support.apple.com/en-us/102618) with AeroSpace | Choose **Record Selected Portion**, adjust the area and click **Record**. | `Cmd+Control+Esc` | Desktop |
| [Windows 11](https://support.microsoft.com/en-gb/windows/apps/use-snipping-tool-to-capture-screenshots) | Drag the rectangle and click **Start**. | Click **Stop** in Snipping Tool. | Videos > Screen Recordings |

On Linux, keep Noctalia's **Screen Recorder** plugin enabled. The region picker uses `slurp`.
Arch installs GPU Screen Recorder. On Ubuntu, install `gpu-screen-recorder-cli` if available
or use the `com.dec05eba.gpu_screen_recorder` Flatpak. The shortcut leaves an active replay
buffer running. Save your clip and stop the buffer before starting a recording.
Avoid running a second GPU Screen Recorder process. Noctalia can stop both recordings.

To save the last 30 seconds on Linux, enable replay in **Settings > Plugins > Screen Recorder**.
Right-click the [recorder](https://github.com/noctalia-dev/official-plugins/tree/main/screen_recorder) in the bar to start buffering.
Right-click again to save a clip. Left-click to stop. Set the plugin source to **Region** to buffer a rectangle.

On macOS, allow screen recording for AeroSpace if prompted. `Cmd+Shift+R` stays available in Brave.
On Windows 11, the **Record Region (dotfiles)** Start menu shortcut opens the
[Snipping Tool recording overlay](https://learn.microsoft.com/en-us/windows/apps/develop/launch/launch-snipping-tool).
Use the current Snipping Tool on the host, including when working in WSL. The built-in `Win+Shift+R` also works.

### Hyprland (Wayland)

| Bind | Action |
|---|---|
| `SUPER+T` | open Kitty |
| `SUPER+E` | open Nautilus |
| `SUPER+C` | close window |
| `SUPER+M` | exit Hyprland |
| `SUPER+V` | toggle floating |
| hold `SHIFT+F13` | Handy push-to-talk dictation |
| `SUPER+P` | pseudotile |
| `SUPER+RETURN` | true fullscreen |
| `SUPER+N` | toggle Noctalia notifications |
| `SUPER+S` | toggle scratchpad workspace |
| `SUPER+SHIFT+S` | move window to scratchpad |
| `SUPER+SPACE` | Noctalia launcher |
| `ALT+L` | Noctalia lock screen |
| `ALT+J` | toggle split |
| `ALT+P` | Noctalia region screenshot → clipboard |
| `CTRL+RETURN` | maximize |
| `SUPER+H/J/K/L` | focus left/down/up/right |
| `SUPER+1..9,0` | switch workspace 1..10 |
| `SUPER+SHIFT+1..9,0` | move window to workspace |
| `SUPER+SHIFT+H/L` | move window to prev/next monitor |
| `SUPER+ALT+H/J/K/L` | swap workspace contents left/down/up/right, keeping workspace numbers fixed |
| `SUPER+scroll` | cycle workspaces |
| `SUPER+LMB/RMB drag` | move/resize floating window |
| `XF86Audio*` | volume / mute / mic mute |
| `XF86MonBrightness*` | screen brightness |

### AeroSpace (macOS)

| Bind | Action |
|---|---|
| hold `Shift+F13` | Handy push-to-talk dictation |
| `Cmd+Option+H/J/K/L` | swap workspace windows left/down/up/right, keeping workspace numbers fixed |
| `Cmd+Option+S` | toggle the dedicated `magic` workspace |
| `Cmd+Option+Shift+S` | move window to the `magic` workspace |

### Tmux (prefix = `C-z`)

| Bind | Action |
|---|---|
| `prefix \|` | split horizontal (keep cwd) |
| `prefix -` | split vertical (keep cwd) |
| `prefix v` (copy mode) | begin selection |
| `prefix C-v` (copy mode) | rectangle toggle |
| `prefix y` (copy mode) | copy + cancel |
| `Ctrl+H/J/K/L` | focus the pane or Neovim split to the left/down/up/right |
| `Alt+H/J/K/L` | resize the pane or Neovim split left/down/up/right |
| `prefix I` | install plugins (TPM) |
| `prefix U` | update plugins (TPM) |

### Kitty (macOS)

| Bind | Action |
|---|---|
| `Cmd+T` | new tab |
| `Cmd+W` | close tab |
| `Cmd+Shift+]/[` | next / previous tab |
| `Cmd+Shift+→/←` | move tab forward / backward |
| `Cmd+D` | new window (split) |
| `Cmd+Shift+D` | close window |
| `Ctrl+Shift+]/[` | next / previous window |
| `Cmd+Shift+J/K` | scroll line down / up |
| `Cmd+Shift+N/U` | scroll page down / up |
| `Cmd+Shift+Home/End` | scroll to top / bottom |
| `Cmd+C / Cmd+V` | copy / paste |
| `Cmd+Shift+F5` | reload config |
| `Cmd+Shift+F6` | debug config |
| `Ctrl+± / Ctrl+0` | font size + / − / reset |

### Fish aliases

| Alias | Expands to |
|---|---|
| `vi` | `nvim` (when nvim is installed) |
| `buu` | `brew update && brew upgrade -y && fisher update` (macOS only) |
