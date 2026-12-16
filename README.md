# dotfiles

My Arch Linux desktop: **Hyprland** (a Wayland window manager that tiles
windows side by side) with a custom **Waybar** bar, **rofi** menus and
**dunst** notifications, all in one dark red/white look ("Casu").

The 2024 bspwm/X11 setup lives on the [`bspwm-2024`](../../tree/bspwm-2024) branch.

Machine it was built on: Ryzen 7 7800X3D, Gigabyte B650 AORUS ELITE AX,
NVIDIA RTX 4070 SUPER (`nvidia-open` driver), one 2560x1440 monitor at 165 Hz.

---

## What's in this repo

The folders mirror where the files live on the computer:

| Folder | Goes to | Needs sudo |
| --- | --- | --- |
| `install.sh` | sets everything up on a fresh Arch install (see "Restoring" below) | asks once |
| `home/` | your home folder (`~`) | no |
| `etc/` | `/etc` (system-wide settings) | yes |
| `boot/` | `/boot` (the GRUB boot menu theme and arrow-key fix) | yes |
| `firefox/` | your Firefox profile folder (copied by `install.sh` once Firefox has made the folder) | no |
| `packages/pacman.txt` | list of programs installed from the official Arch repos | – |
| `packages/aur.txt` | list of programs installed from the AUR (community packages, built with `yay`) | – |
| `vms/` | virtual machine network setup, loaded by `install.sh` | – |

### Home folder (`home/`)

| Path | What it is |
| --- | --- |
| `.config/hypr/hyprland.lua` | Hyprland's main settings: monitor, look, animations, window rules, scratchpads, autostart |
| `.config/hypr/keybinds.lua` | All keyboard shortcuts (table below) |
| `.config/hypr/hyprlock.conf` | Lock screen look |
| `.config/hypr/hypridle.conf` + `autolock-warning.sh` | Locks after 15 minutes idle, with a warning popup 30 s before |
| `.config/hypr/hyprpaper.conf` | Wallpaper (`~/Pictures/wallpaper.jpg`) |
| `.config/hypr/now-playing.sh` | Song line shown on the lock screen |
| `.config/waybar/` | The bar: `config.jsonc` (what's on it), `style.css` (how it looks), `scripts/` (every module and menu) |
| `.config/rofi/` | Only the parts in use: `config.rasi`, `colors/casu.rasi` and `launchers/type-1/` (launcher + the `style-6` theme all menus borrow). Originally from [adi1090x/rofi](https://github.com/adi1090x/rofi) |
| `.config/dunst/dunstrc` | Notification popups |
| `.config/alacritty/alacritty.toml` | Terminal |
| `.config/zathura/zathurarc` | PDF viewer: background, status bar and command line in the bar colour |
| `.config/qt6ct/`, `.config/kdeglobals`, `.local/share/color-schemes/Casu.colors` | Dark Casu colours for Qt/KDE apps (Dolphin, Flameshot settings) |
| `.config/gtk-3.0/`, `.config/gtk-4.0/` | Dark theme, Papirus icons, Bibata cursor and Iosevka 11 for GTK apps |
| `.config/fontconfig/fonts.conf` | Makes Iosevka the default font for every app that doesn't pick its own (Firefox keeps its original fonts: FreeSans for web pages, Adwaita Sans for its menus) |
| `.local/share/fonts/` | Hand-installed fonts: Iosevka Nerd Font (lock screen song line), JetBrains Mono Nerd Font, Grape Nuts, feather icons |
| `.config/wireplumber/wireplumber.conf.d/51-yeti-soft-volume.conf` | Smooth volume for the Blue Yeti (see audio note below) |
| `.config/spicetify/` | Spotify theme "Casu" + `spotify-themed.sh` wrapper |
| `.local/share/applications/spotify-launcher.desktop` | Makes the Spotify menu entry start the themed version |
| `.config/vesktop/settings/` | Discord (Vesktop) custom CSS and settings |
| `.config/nvim/` | Neovim (vim-plug + coc.nvim completion). Also ngspice support: `.cir`/`.ckt` files open as SPICE, extra highlighting in `after/syntax/spice.vim`, and about 40 netlist templates in `snippets/spice.snippets` (Tab picks from the menu, Enter (or Ctrl+Y) accepts, Tab jumps between fields, even when the word menu pops up while typing in one; highlight a menu item first with Ctrl+N or Down to pick from it) |
| `.config/flameshot/` | Screenshot tool settings |
| `.config/mimeapps.list` | Which app opens which file type |
| `.claude/` | Claude Code: global instructions, settings, the desktop notification hook, and the claude-hud status line settings (weekly usage always shown) |
| `.zshrc` | Shell |
| `Pictures/wallpaper.jpg` | Wallpaper |

### System files (`etc/`)

| File | What it does |
| --- | --- |
| `ly/config.ini` | ly, the text-mode login screen (colours, big clock) |
| `pam.d/ly` | Unlocks the GNOME keyring automatically when you log in (saved Wi-Fi/app passwords) |
| `pacman.conf` | *(reference copy: `install.sh` makes these edits in place)* Coloured pacman output, `ILoveCandy`, 5 parallel downloads, verbose package lists |
| `xdg/reflector/reflector.conf` | Reflector settings: every week it rebuilds `/etc/pacman.d/mirrorlist` with the 10 fastest of the 20 most up-to-date US download servers (HTTPS only), so updates stay fast |
| `makepkg.conf` | *(reference copy, edited in place)* `!debug` in OPTIONS so AUR builds don't make extra `-debug` packages |
| `modules-load.d/it87.conf` + `modprobe.d/it87.conf` | Loads the motherboard's fan-sensor driver (it87) so the bar can show CPU fan speed |
| `modprobe.d/rtw89.conf` | Turns off power saving on the Realtek RTL8852CE Wi-Fi card (driver `rtw89`). Without it the card's firmware crashes when waking up and Wi-Fi drops (`SER catches error`, `failed to leave lps state` in `journalctl -k`). Takes effect after a reboot |
| `default/grub` | GRUB boot menu settings: uses the WinTux theme, 2560×1440, 30-second countdown, starts on the neutral entry, looks for Windows (os-prober), and the `nvidia_drm.modeset=1` boot option |
| `grub.d/09_wintux_menu` | Lays the boot menu out left to right (Advanced Linux, Linux, neutral, Windows, UEFI settings) so the arrow keys move between the two hands. It switches off the stock `10_linux` and prints its entries itself, in that order |
| `grub.d/30_uefi-firmware` | *(reference copy, not copied over)* The stock GRUB script with one small edit (`--class efi`), which tells the theme which picture to show for "UEFI settings". `install.sh` adds the same tag to the new machine's own `30_uefi-firmware`; `09_wintux_menu` tags "Advanced options" by itself |

### Firefox (`firefox/`)

| File | What it does |
| --- | --- |
| `user.js` | Switches on the hidden setting that lets Firefox load the two style files below |
| `chrome/userChrome.css` | Firefox's frame (tab strip, toolbar, menus, panels, sidebar) in the bar colour `#0F0F17`; address bar, search fields and the selected tab one shade lighter (`#1A1A26`). Uses Firefox 158's colour names, which change between versions |
| `chrome/userContent.css` | The new tab / home page and blank tabs in the same colours |

### Boot menu theme (`boot/`)

| File | What it does |
| --- | --- |
| `grub/themes/win-tux-dualboot-fullscreen/` | The WinTux GRUB theme: two wireframe hands, Tux on the left and the Windows logo on the right. The hand for the highlighted entry lights up (one picture per entry in `icons/`); the neutral entry in the middle shows both dimmed |
| `grub/x86_64-efi/normal.mod` | GRUB's menu module with one change, so **Left/Right** move between the hands (stock GRUB only moves with Up/Down, and Right boots the highlighted entry). Up/Down still work; only Enter boots. `install.sh` copies it to `/boot/grub/x86_64-efi/` if it fits the installed GRUB |
| `grub/menu-left-right.patch` | The change itself (three lines in GRUB's `grub-core/normal/menu.c`) |
| `grub/build-normal-mod.sh` | Rebuilds `normal.mod` for whatever GRUB is installed now (downloads Arch's source, applies the patch, checks it fits, saves it here). Needed only when a newer GRUB has been put on the boot partition with `grub-install`, which also puts the stock menu module back. A plain `pacman -Syu` doesn't touch the boot partition, so it keeps working |

### Virtual machines (`vms/`)

Virtual machines run with QEMU/KVM, managed by libvirt (a background service that starts and stops VMs) and the **Virtual Machine Manager** app (`virt-manager`). No VMs are stored here, only what's needed to make new ones: the packages (in `pacman.txt`), the setup in `install.sh`, and the lab network.

| File | What it does |
| --- | --- |
| `lab-isolated.xml` | A private network `10.10.10.0/24` (bridge `virbr1`) with no route to the internet, for lab machines to talk to each other only. Starts automatically |

---

## Features

### Keyboard shortcuts (Super = Windows key)

| Keys | Action |
| --- | --- |
| Super + Enter | Terminal (Alacritty) |
| Super + Space | App launcher |
| Super + S | Scratchpad terminal (a floating terminal that slides in/out) |
| Super + C | Claude scratchpad: a floating terminal running Claude Code. It starts a **fresh conversation** whenever the window is created (first Super+C after login, or after closing it with Super+Shift+Q); older ones are still under `claude --resume`. Exiting Claude leaves a normal shell |
| Super + P | Screenshot of a selected area (copied to the clipboard) |
| Super + M | Lock screen |
| Super + Shift + Q | Close window |
| Super + Shift + E | Log out |
| Super + Shift + Escape | Reload Hyprland config |
| Super + Shift + R | Reload config and restart the bar |
| Super + H/J/K/L | Focus left/down/up/right |
| Super + Shift + H/J/K/L | Swap window in that direction |
| Super + Ctrl + H/J/K/L | Open the next window on that side (with a short popup saying which side) |
| Super + Alt (+ Shift) + H/J/K/L | Grow (shrink) a window |
| Super + arrows | Move a floating window |
| Super + 1-0 | Go to workspace 1-10 |
| Super + Shift + 1-0 | Send window to workspace 1-10 |
| Super + T / Super + Shift + T / Super + F | Tiled / floating / fullscreen |
| Super + left-drag / right-drag | Move / resize a window with the mouse |
| Left-drag a window edge | Resize a window (no Super needed) |
| Super + = | Even out all tiled windows on the workspace; a floating window goes back to 60% of the screen, centred (a scratchpad to its usual spot) |
| Mouse thumb button | In terminals: taps Space (Claude Code voice input). Elsewhere it's still "back" |

Caps Lock acts as Escape. Key repeat: 175 ms delay, 60 per second.

### The bar (bottom of the screen)

- **Left:** workspaces 1-5 (firefox, claude, terminals, spotify, discord) with a red underline on the active one; Claude session count; CPU temperature and usage; GPU; **fans** ("CPU rpm · GPU rpm", needs the it87 files in `etc/`); memory; disk (space used on `/` and how full it is); **updates** count.
- **Centre, now playing:** artist, title and time of the current song (Spotify first, else any player), dims while paused, with previous/play/next buttons. Clicking the song jumps to the Spotify workspace.
- **Right:** network speed; **Wi-Fi drawer** (click the icon to slide the network name out, click the name for the Wi-Fi menu); notification **bell**; tray; **volume** (scroll to change, click to mute: the icon slides over the number); **clock drawer** (click to slide the full date out); **power** button.
- No hover tooltips anywhere.

### Menus (all rofi, same look; click outside to close)

- **Launcher** (Super+Space): apps, with a styled error popup if something fails to start.
- **Notifications** (click the bell): click a notification to re-open it and jump to its app; Delete or a middle-click marks one read without opening it (the highlight follows the mouse); Enter / "Clear all" clears everything. Middle-click the bell clears history, right-click toggles do-not-disturb.
- **Updates** (click the updates count): lists pending updates (AUR ones tagged), with a scrollbar when there are more than 10; the wheel or arrow keys move a red ❯ through the list. "Upgrade all" opens a floating terminal that runs `yay -Syu` with a summary at the end (and a restart hint if the kernel changed). Test without installing anything: `sh ~/.config/waybar/scripts/system-upgrade.sh --demo`.
- **Wi-Fi** (click the network name): networks sorted by signal, connect, enter a password for new secured networks, disconnect, turn Wi-Fi on/off.
- **Power**: Close all windows / Lock / Log out / Reboot / Shut down (all but Lock ask to confirm).
  - **Close all windows** asks "Close all N windows?", then politely closes every window on every workspace (scratchpads too), waits up to 8 s, and for any window that's still open (e.g. unsaved work) shows a "Still open: App" notice you can click to jump to it.

### Other touches

- Notifications (dunst) appear bottom-right; left-click = open, middle = dismiss, right = dismiss all.
- Claude Code pops up a desktop notification when it finishes or needs you, but **only when its window isn't focused** (`.claude/hooks/desktop-notify.py`). Clicking the notification, or its entry in the bell list after it has timed out, takes you back to that session (the Claude scratchpad slides in, or its terminal gets focused).
- Clicking an app's notification (Claude Desktop, Discord, ...) can bring that app's window to the front (`focus_on_activate` in `hyprland.lua`).
- The GRUB boot menu is the WinTux theme: pick Linux or Windows with the Left/Right arrow keys, moving between two hands. It starts on the neutral entry in the middle; if the 30-second countdown runs out there, Linux boots.
- Spotify, Discord (Vesktop), Dolphin and other Qt/KDE apps, the lock screen and the login screen all use the same Casu colours.

---

## Restoring on a fresh Arch install

### Disk layout (1 TB SSD, Windows + Arch)

Unplug the 3.6 TB "Poker" drive first so nothing lands on it by mistake.

| # | Partition | Size | Made by |
| --- | --- | --- | --- |
| 1 | EFI boot partition (FAT32, mounted at `/boot`) | 1 GiB | you, from the Arch USB, **before** installing Windows, so Windows reuses it |
| 2 | Microsoft reserved | 16 MiB | Windows setup |
| 3 | Windows | 500 GiB | Windows setup (type `512000` MB) |
| 4 | Windows recovery | ~1 GiB | Windows setup |
| 5 | Linux swap | 8 GiB | you |
| 6 | Arch root `/` (ext4) | 120 GiB | you |
| 7 | Arch home `/home` (ext4) | the rest (~300 GiB) | you |

Install Windows first, then Arch. In Windows, turn off Fast Startup (it leaves the disk half-locked for Linux).

### Before you run the script (your normal Arch Wiki install)

The script takes over once the base system boots on its own. By then you should have:

- partitions made and mounted as above, `fstab` generated (`genfstab -U`)
- time zone, locale and hostname set
- your user created and in `wheel`, with `%wheel ALL=(ALL:ALL) ALL` enabled in `visudo`
- GRUB installed: `grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB` (the script adds the theme and builds the menu)
- `networkmanager` in your `pacstrap` line and `NetworkManager.service` enabled, so you're online after the reboot
- `git` installed
- rebooted into the new system and logged in as your user at the text console

### Run the script

```sh
git clone https://github.com/calebsuhy/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

It asks for your sudo password once and then runs straight through. It stops at the first real error and names the step; fix it and run it again (finished steps are skipped or redone harmlessly). In order, it:

1. checks `/boot` is the EFI partition, GRUB is installed and you're online
2. switches on pacman's colour / ILoveCandy / verbose lists and makepkg's `!debug` (edited in place, so newer Arch versions of those files are kept)
3. picks the fastest mirrors with Reflector
4. installs `packages/pacman.txt`, then builds `yay` and installs `packages/aur.txt`
5. installs the npm extra `svlangserver` (SystemVerilog in Neovim)
6. copies `home/` into your home folder, adds zsh-autosuggestions and the `pure` prompt, makes zsh your shell, rebuilds the font cache, sets the GTK font and dark mode
7. copies `etc/` into `/etc` (owned by root), tags the UEFI-settings boot entry, copies the WinTux theme and rebuilds the boot menu (checks Windows was found)
8. turns on ly (tty2), NetworkManager, Bluetooth, SSD trim, weekly Reflector and libvirt
9. adds you to `libvirt`, sets the `default` and `lab-isolated` VM networks to start at boot
10. sets the Blue Yeti's hardware volume to full and saves it
11. installs the Neovim plugins and coc extensions
12. if possible yet: Firefox colours, Spotify theme, and your private repos (next section)

It finishes with a list of anything still to do. Then reboot; at the ly login screen pick **Hyprland** (the plain one, not "uwsm").

### After the first login

1. Open **Firefox** once and close it. Open **Spotify** once and close it. Sign in to GitHub: `gh auth login`.
2. Run `~/dotfiles/install.sh` again. This time it also copies the Firefox colours, applies the Spotify theme, and clones `~/code` and Claude's memory notes (both private repos).
3. **Claude Code:** sign in with `claude`, then reinstall the claude-hud status line plugin (`/plugin`).
4. **Keyring:** the first time an app wants to save a password, create a keyring named **login** with the **same password as your user account**. That's what makes it unlock on login. (If you later change your login password with `passwd`, the keyring won't follow.)

Notes:

- **LaTeX** comes from pacman (the `texlive-*` packages in `pacman.txt`, about 450 MB): pdflatex, lualatex, xelatex, the common LaTeX packages and `latexmk` for vimtex. For absolutely everything: `sudo pacman -S texlive`.
- **C/C++ completion** uses the system `clangd` from the `clang` package, so it updates with the system.
- Keep coc.nvim up to date (`:PlugUpdate coc.nvim`): old versions leave their pop-up boxes stuck on screen with newer Neovim.
- To make a VM, open Virtual Machine Manager and either install from an ISO or pick **Import existing disk image** for a ready-made disk. Before finishing, tick **Customize configuration** to add a second network card on `lab-isolated` if the VM should be on the lab network. Keep VM disks under `/home` (the big partition).
- Restart pieces after edits: `pkill dunst` (it restarts itself on the next notification), Super+Shift+R for the bar.

---

## Not included (on purpose)

Passwords, tokens and login data (`~/.claude.json`, keyrings, browser profiles apart from the three Firefox style files), app caches, virtual machine disk images (too big), the Spicetify backup of Spotify's original files, and the unused rofi theme pack.
