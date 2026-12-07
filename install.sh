#!/usr/bin/env bash
# install.sh: turn a fresh, hand-installed Arch system into the Casu desktop.
#
# Run it as your normal user (not root), from a text console, after the
# Arch Wiki install and the first reboot into the new system:
#
#   git clone https://github.com/calebsuhy/dotfiles.git ~/dotfiles
#   ~/dotfiles/install.sh
#
# It runs straight through and stops at the first real error. Running it again
# is safe: finished steps are skipped or simply redone. Run it a second time
# after the first login to finish the parts that need the desktop (Firefox
# colours, Spotify theme, private GitHub repos). See README.md.

set -euo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TODO=()       # things left for you to do, printed at the end
STEP="starting up"

# ---------- helpers ----------------------------------------------------------

bold=$'\e[1m'; red=$'\e[31m'; green=$'\e[32m'; yellow=$'\e[33m'; reset=$'\e[0m'

step()  { STEP="$1"; printf '\n%s==> %s%s\n' "$bold$red" "$1" "$reset"; }
ok()    { printf '    %s✓%s %s\n' "$green" "$reset" "$1"; }
note()  { printf '    %s!%s %s\n' "$yellow" "$reset" "$1"; }
later() { TODO+=("$1"); note "$1"; }
die()   { printf '\n%s✗ %s%s\n' "$red$bold" "$1" "$reset" >&2; exit 1; }

trap 'printf "\n%s✗ Stopped with an error during: %s (line %s)%s\n" "$red$bold" "$STEP" "$LINENO" "$reset" >&2;
      echo "  Fix the problem above, then run this script again." >&2' ERR

# ---------- 1. checks before touching anything -------------------------------

step "Checking the system is ready"

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not as root (it uses sudo itself)."
[[ -f "$DOT/packages/pacman.txt" ]] || die "Can't find the dotfiles next to this script ($DOT)."

[[ "$(findmnt -n -o FSTYPE /boot 2>/dev/null)" == vfat ]] \
  || die "/boot isn't the EFI partition. Mount it at /boot (and add it to fstab) first."
[[ -d /boot/grub ]] || die "/boot/grub is missing. Run grub-install first (Arch Wiki: GRUB, UEFI)."

curl -fsI --max-time 15 https://archlinux.org >/dev/null \
  || die "No internet connection. Connect first (e.g. nmtui), then run this again."
ok "boot partition, GRUB and internet look fine"

echo "    sudo needs your password once; it is kept fresh while the script runs."
sudo -v || die "sudo doesn't work for $USER. Add yourself to wheel and enable %wheel in visudo."
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &
SUDO_KEEPALIVE=$!
trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null || true' EXIT

# ---------- 2. pacman and makepkg settings ----------------------------------
# Small edits made in place, so a newer Arch keeps its own new versions of
# these files. (The copies in etc/ are kept for reference only.)

step "pacman and makepkg settings"

pc=/etc/pacman.conf
sudo sed -i 's/^#Color$/Color/; s/^#VerbosePkgLists$/VerbosePkgLists/; s/^#ParallelDownloads/ParallelDownloads/' "$pc"
grep -qx 'ILoveCandy' "$pc" || sudo sed -i '/^Color$/a ILoveCandy' "$pc"
for line in Color ILoveCandy VerbosePkgLists; do
  grep -qx "$line" "$pc" || die "Couldn't switch on '$line' in $pc. Edit it by hand, then rerun."
done
ok "pacman: colour, ILoveCandy, verbose lists, parallel downloads"

mc=/etc/makepkg.conf
sudo sed -i -E '/^OPTIONS=/s/([( ])debug([ )])/\1!debug\2/' "$mc"
grep -qE '^OPTIONS=.*[( ]!debug[ )]' "$mc" || die "Couldn't set !debug in OPTIONS in $mc."
ok "makepkg: no extra -debug packages from AUR builds"

# ---------- 3. fast download servers ----------------------------------------

step "Picking the fastest download servers (Reflector, about 30 s)"

sudo pacman -Syu --needed --noconfirm reflector
sudo install -D -m 644 "$DOT/etc/xdg/reflector/reflector.conf" /etc/xdg/reflector/reflector.conf
if sudo systemctl start reflector.service; then
  ok "mirror list rebuilt"
else
  note "Reflector failed; carrying on with the default mirrors (slower downloads)"
fi

# ---------- 4. official packages ---------------------------------------------

step "Installing official packages ($(wc -l < "$DOT/packages/pacman.txt") in the list)"

sudo pacman -Syu --needed --noconfirm - < "$DOT/packages/pacman.txt"
ok "official packages installed"

# ---------- 5. yay and AUR packages ------------------------------------------

step "Installing yay and the AUR packages"

if ! command -v yay >/dev/null; then
  build="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/yay.git "$build/yay"
  (cd "$build/yay" && makepkg -si --noconfirm)
  rm -rf "$build"
  ok "yay built and installed"
fi

yay -S --needed --noconfirm --removemake \
    --answerclean None --answerdiff None --answeredit None \
    - < "$DOT/packages/aur.txt"
ok "AUR packages installed"

# ---------- 6. npm extras -----------------------------------------------------
# Not a pacman package: the SystemVerilog language server that Neovim's coc
# uses. (The "pure" shell prompt is downloaded in step 7, next to
# zsh-autosuggestions, because .zshrc loads it from ~/.zsh/pure.)

step "Shell prompt and language server (npm)"

for pkg in @imc-trading/svlangserver; do
  if npm ls -g --depth=0 "$pkg" >/dev/null 2>&1; then
    ok "$pkg already there"
  else
    sudo npm install -g "$pkg"
    ok "$pkg installed"
  fi
done

# ---------- 7. your own config files -----------------------------------------

step "Copying your config files into $HOME"

# Spicetify writes its own notes into config-xpui.ini once the theme is on;
# don't wipe those on a second run.
spice_ini="$HOME/.config/spicetify/config-xpui.ini"
[[ -f "$spice_ini" ]] && cp -a "$spice_ini" "$spice_ini.keep"
cp -a "$DOT/home/." "$HOME/"
[[ -f "$spice_ini.keep" ]] && mv "$spice_ini.keep" "$spice_ini"
ok "home/ copied"

if [[ ! -d "$HOME/.zsh/zsh-autosuggestions" ]]; then
  git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$HOME/.zsh/zsh-autosuggestions"
fi
ok "zsh-autosuggestions in place"

if [[ ! -d "$HOME/.zsh/pure" ]]; then
  git clone --depth 1 https://github.com/sindresorhus/pure "$HOME/.zsh/pure"
fi
ok "pure prompt in place"

if [[ "$(getent passwd "$USER" | cut -d: -f7)" != /usr/bin/zsh ]]; then
  sudo chsh -s /usr/bin/zsh "$USER"
  ok "login shell changed to zsh"
fi

fc-cache -f >/dev/null
ok "font cache rebuilt"

# GTK interface font and dark mode live in a settings database, not a file. It
# needs the per-user message bus, which a text-console login normally has.
# Dark mode matters for Firefox: it follows this setting, and without it its
# text stays dark on the dark theme in firefox/.
if gsettings set org.gnome.desktop.interface font-name 'Iosevka 11' 2>/dev/null \
   && gsettings set org.gnome.desktop.interface document-font-name 'Iosevka 11' \
   && gsettings set org.gnome.desktop.interface monospace-font-name 'Iosevka 11' \
   && gsettings set org.gnome.desktop.interface color-scheme prefer-dark; then
  ok "GTK fonts set to Iosevka 11, dark mode on"
else
  later "GTK fonts and dark mode not set yet: run this script again after logging in to Hyprland"
fi

# ---------- 8. system files and the boot menu --------------------------------

step "System files and the WinTux boot menu"

# Everything in etc/ except the three files edited in place (steps 2 and below).
skip='^(pacman\.conf|makepkg\.conf|grub\.d/30_uefi-firmware)$'
while IFS= read -r -d '' f; do
  rel="${f#"$DOT/etc/"}"
  [[ "$rel" =~ $skip ]] && continue
  sudo install -D -m "$(stat -c %a "$f")" "$f" "/etc/$rel"
  ok "/etc/$rel"
done < <(find "$DOT/etc" -type f -print0)

# UEFI-settings entry: tag it so the theme shows the right picture.
uefi=/etc/grub.d/30_uefi-firmware
if ! grep -q -- "--class efi" "$uefi"; then
  sudo sed -i '/menuentry .\$LABEL. /s/ \\\$menuentry_id_option/ --class efi \\$menuentry_id_option/' "$uefi"
fi
if grep -q -- "--class efi" "$uefi"; then
  ok "UEFI settings entry tagged"
else
  later "Couldn't tag the UEFI settings entry (it shows no picture): add --class efi to its menuentry line in $uefi"
fi
# "Advanced options" needs no edit: 09_wintux_menu tags it on every rebuild.

sudo mkdir -p /boot/grub/themes
sudo cp -r "$DOT/boot/grub/themes/." /boot/grub/themes/
ok "WinTux theme copied"

# Left/Right arrow keys move between the hands: a GRUB menu module (normal.mod)
# built with boot/grub/menu-left-right.patch. It only fits the GRUB it was
# built for, so it is copied only if it links to GRUB exactly like the stock one.
links() { nm -u "$1" | sort; nm -g --defined-only "$1" | awk '{print $3}' | sort; }
mod="$DOT/boot/grub/x86_64-efi/normal.mod"
if cmp -s <(links "$mod") <(links /usr/lib/grub/x86_64-efi/normal.mod); then
  sudo cp "$mod" /boot/grub/x86_64-efi/normal.mod
  ok "boot menu Left/Right arrow keys set"
else
  later "Boot menu Left/Right keys not set (GRUB is newer than the saved module): run bash $DOT/boot/grub/build-normal-mod.sh, then the sudo cp line it prints"
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg
if sudo grep -qi windows /boot/grub/grub.cfg; then
  ok "boot menu rebuilt, Windows found"
else
  later "Boot menu has no Windows entry: check Windows is installed on this disk, then run: sudo grub-mkconfig -o /boot/grub/grub.cfg"
fi

# ---------- 9. background services ------------------------------------------

step "Turning on services"

sudo systemctl disable getty@tty2.service 2>/dev/null || true   # ly takes tty2
sudo systemctl enable ly@tty2.service NetworkManager.service bluetooth.service \
                      fstrim.timer reflector.timer libvirtd.service
ok "ly login screen, network, Bluetooth, SSD trim, weekly mirrors, libvirt"

# ---------- 10. virtual machines --------------------------------------------

step "Virtual machine networks"

sudo usermod -aG libvirt "$USER"
sudo systemctl start libvirtd.service
virsh() { sudo virsh -c qemu:///system "$@"; }
virsh net-autostart default >/dev/null
if ! virsh net-info lab-isolated >/dev/null 2>&1; then
  virsh net-define "$DOT/vms/lab-isolated.xml" >/dev/null
fi
virsh net-autostart lab-isolated >/dev/null
ok "libvirt group, 'default' network and 'lab-isolated' network (start at boot)"

# ---------- 11. Blue Yeti volume ---------------------------------------------

step "Blue Yeti hardware volume"

if amixer -c Microphone sget Speaker >/dev/null 2>&1; then
  amixer -q -c Microphone sset Speaker 100%
  sudo alsactl store
  ok "Yeti speaker at 100% and saved (the bar does the volume in software)"
else
  later "Blue Yeti not found: plug it in and run this script again (or skip if it's gone)"
fi

# ---------- 12. Neovim plugins ----------------------------------------------

step "Neovim plugins"

plug="$HOME/.local/share/nvim/site/autoload/plug.vim"
[[ -f "$plug" ]] || curl -fsSLo "$plug" --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
if nvim --headless +PlugInstall +qa >/dev/null 2>&1; then
  ok "vim-plug plugins installed"
else
  later "Neovim plugins failed: open nvim and run :PlugInstall"
fi
if [[ -d "$HOME/.config/coc/extensions/node_modules/coc-snippets" ]]; then
  ok "coc extensions already there"
elif nvim --headless +'CocInstall -sync coc-clangd coc-pyright coc-snippets' +qa >/dev/null 2>&1; then
  ok "coc extensions installed"
else
  later "coc extensions failed: open nvim and run :CocInstall coc-clangd coc-pyright coc-snippets"
fi

# ---------- 13. parts that need the desktop (second run) ---------------------

step "Finishing touches that need the desktop"

# Firefox: its profile folder only exists after Firefox has been opened once.
profile="$(find "$HOME/.mozilla/firefox" "$HOME/.config/mozilla/firefox" -maxdepth 1 \
           -type d -name '*.default-release' 2>/dev/null | head -1 || true)"
if [[ -n "$profile" ]]; then
  cp -a "$DOT/firefox/." "$profile/"
  ok "Firefox colours copied (restart Firefox to see them)"
else
  later "Firefox colours: open Firefox once, close it, then run this script again"
fi

# Spotify: spotify-launcher downloads Spotify the first time it's opened.
spot="$HOME/.local/share/spotify-launcher/install/usr/share/spotify"
if [[ -d "$spot/Apps/xpui" ]]; then
  ok "Spotify theme already on"
elif [[ -f "$spot/Apps/xpui.spa" ]]; then
  if spicetify backup apply; then
    ok "Spotify theme applied"
  else
    later "Spotify theme failed: close Spotify, then run 'spicetify backup apply'"
  fi
else
  later "Spotify theme: open Spotify once, close it, then run this script again"
fi

# Private repos: need you signed in to GitHub (gh auth login).
memdir="$HOME/.claude/projects/${HOME//\//-}/memory"
if gh auth status >/dev/null 2>&1; then
  gh auth setup-git
  [[ -d "$HOME/code/.git" ]] || git clone https://github.com/calebsuhy/code.git "$HOME/code"
  ok "~/code"
  if [[ -d "$memdir/.git" ]]; then
    ok "Claude memory"
  elif [[ -z "$(ls -A "$memdir" 2>/dev/null)" ]]; then
    rmdir "$memdir" 2>/dev/null || true
    git clone https://github.com/calebsuhy/claude-memory.git "$memdir"
    ok "Claude memory"
  else
    later "Claude memory folder already has files: move them aside, then run this script again"
  fi
else
  later "Private repos (~/code, Claude memory): run 'gh auth login', then this script again"
fi

# ---------- 14. summary ------------------------------------------------------

STEP="summary"
printf '\n%s==> Done.%s\n' "$bold$green" "$reset"

TODO+=("Claude Code: run 'claude' to sign in, then reinstall the claude-hud plugin with /plugin")
TODO+=("Keyring: when an app first asks, make a keyring named 'login' with your login password")

echo
echo "Still to do:"
for t in "${TODO[@]}"; do echo "  - $t"; done
echo
echo "If this was the first run: reboot now (sudo reboot), log in at the ly screen"
echo "and pick plain 'Hyprland'. Then run ~/dotfiles/install.sh once more."
