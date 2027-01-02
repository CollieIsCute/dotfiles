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

In Codex, run `/theme` and select `noctalia` once.
Start a new Codex session after changing the wallpaper.

## Menu bar (macOS)

AeroSpace uses `i3Ordered` in the menu bar. Each monitor shows one workspace, even when it is empty.
New numbered workspaces open on the main monitor. To see the current assignments, run

```sh
aerospace list-workspaces --monitor all --visible --format '%{monitor-name} %{workspace}'
```

Choose which apps to show in **System Settings > Menu Bar**.
Hold Command and drag an icon to move it.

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

### Desktop

On macOS, `Super` means `Cmd` and `Alt` means `Option`. On Linux, `Super` is the Windows key.

| Bind | Action |
|---|---|
| `Super+H/J/K/L` | focus left/down/up/right across monitors |
| `Super+1–9,0` | switch to workspace 1–10 (`0` selects 10) |
| `Super+Shift+1–9,0` | move the window and focus to workspace 1–10 |
| `Super+Alt+H/J/K/L` | swap all windows with the adjacent monitor, keeping workspace numbers fixed |
| `Super+Enter` | toggle fullscreen |
| hold `Shift+F13` | dictate with Handy |
| `Alt+P` | copy a screenshot of the selected region to the clipboard |
| `Alt+Shift+P` | [record a region](#record-a-region) (also on Windows) |

| Action | macOS | Linux |
|---|---|---|
| Move the window to another monitor and keep focus | `Cmd+Shift+H/J/K/L` left/down/up/right | `Super+Shift+H/L` previous/next |
| Toggle floating | `Cmd+Shift+Space` | `Super+V` |
| Toggle the `magic` scratchpad | `Cmd+Option+S` | `Super+S` |
| Move the window to `magic` | `Cmd+Option+Shift+S` | `Super+Shift+S` |

On macOS, hover over a window to focus it. `Cmd+H/J/K/L` crosses monitors at the edge.
Add `Shift` to move the window directly to the adjacent monitor. If there is none in that direction, the window stays put.
The pointer follows focus across windows and workspaces. On an empty workspace, it moves to that monitor.

### Linux only

| Bind | Action |
|---|---|
| `Super+T` / `Super+E` | open Kitty / Nautilus |
| `Super+C` | close window |
| `Super+M` | end the desktop session |
| `Super+P` | pseudotile |
| `Super+Space` / `Super+N` | toggle the Noctalia launcher / notifications |
| `Alt+L` | lock the screen |
| `Alt+J` | toggle split |
| `Ctrl+Enter` | maximize |
| `Super+scroll` | cycle workspaces |
| `Super+LMB/RMB drag` | move/resize a floating window |
| `XF86Audio*` | volume / mute / mic mute / playback |
| `XF86MonBrightness*` | screen brightness |

### Record a region

Press `Esc` to cancel the selection.

| Platform | Start | Stop | Default folder |
|---|---|---|---|
| Linux | Drag to select, then release. | Repeat the shortcut. | `~/Videos/Recordings` |
| macOS | Choose **Record Selected Portion**, then click **Record**. | `Cmd+Control+Esc` | Desktop |
| Windows 11 | Select an area, then click **Start**. | Click **Stop** in Snipping Tool. | Videos > Screen Recordings |

- On Ubuntu, install `gpu-screen-recorder-cli` or the `com.dec05eba.gpu_screen_recorder` Flatpak.
- In Noctalia, select **Enable Replay Buffer** under **Settings > Plugins > Screen Recorder**. Right-click the recorder icon to start buffering and again to save a clip. Left-click to stop buffering before recording.
- Run only one GPU Screen Recorder session at a time.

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

### Kitty

`Ctrl` shortcuts work on both platforms. `Cmd` shortcuts are for macOS.

| Bind | Action |
|---|---|
| `Cmd+T` | new tab |
| `Cmd+W` | close tab |
| `Cmd+Shift+]/[` | next / previous tab |
| `Cmd+Shift+→/←` | move tab forward / backward |
| `Cmd+D` | new window (split) |
| `Cmd+Shift+D` | close window |
| `Ctrl+Shift+]/[` | next / previous window |
| `Cmd+Shift+↓/↑` | scroll line down / up |
| `Cmd+Shift+N/U` | scroll page down / up |
| `Cmd+Shift+Home/End` | scroll to top / bottom |
| `Cmd+C / Cmd+V` | copy / paste |
| `Ctrl+Shift+F5` or `Cmd+Shift+F5` | reload config |
| `Cmd+Shift+F6` | debug config |
| `Ctrl+± / Ctrl+0` | font size + / − / reset |

### Fish aliases

| Alias | Expands to |
|---|---|
| `vi` | `nvim` (when nvim is installed) |
| `buu` | `brew update && brew upgrade -y && fisher update` (macOS only) |
