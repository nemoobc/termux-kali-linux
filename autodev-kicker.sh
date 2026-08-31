#!/data/data/com.termux/files/usr/bin/bash
# =====================================================================
# termux-kali-linux / Installer
# Satu kali jalan, selesai. Kotak aman di ~/.kali-termux
#
# Usage:
#   bash autodev-kicker.sh              # install dari local clone
#   curl -sL URL | bash                # install dari GitHub
# =====================================================================

set -e

REPO="nemoobc/termux-kali-linux"
BRANCH="main"
DEST="$HOME/.kali-termux"
USR_BIN="/data/data/com.termux/files/usr/bin"
BASHRC="$HOME/.bashrc"
MARK_START="# >>> AUTODEV-TERMUX-BEAUTIFY >>>"
MARK_END="# <<< AUTODEV-TERMUX-BEAUTIFY <<<"

# ---------- warna ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()  { printf "${CYAN}▶ %s${NC}\n" "$1"; }
ok()    { printf "${GREEN}✓ %s${NC}\n" "$1"; }
warn()  { printf "${YELLOW}⚠ %s${NC}\n" "$1"; }
err()   { printf "${RED}✗ %s${NC}\n" "$1"; exit 1; }

echo ""
echo "🔧 Termux Kali Linux Installer"
echo "================================="
echo ""

# ---------- 1. Cek Termux ----------
info "Mengecek environment..."
if [ ! -d "/data/data/com.termux" ]; then
  err "Bukan Termux! Tool ini hanya untuk Termux."
fi
ok "Termux terdeteksi"

# ---------- 2. Cek dependency ----------
info "Mengecek dependency..."
for cmd in bash curl; do
  if ! command -v "$cmd" &>/dev/null; then
    err "'$cmd' tidak ditemukan. Install: pkg install $cmd"
  fi
done
ok "Semua dependency ada"

# ---------- 3. Download kali-motd ----------
info "Download kali-motd..."
mkdir -p "$DEST/bin"

# Cek apakah jalan dari local clone atau curl pipe
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/bin/kali-motd" ]; then
  cp "$SCRIPT_DIR/bin/kali-motd" "$DEST/bin/kali-motd"
  ok "Copy dari local clone"
else
  curl -sL "https://raw.githubusercontent.com/$REPO/$BRANCH/bin/kali-motd" -o "$DEST/bin/kali-motd" \
    || err "Gagal download kali-motd"
  ok "Download dari GitHub"
fi
chmod +x "$DEST/bin/kali-motd"

# ---------- 4. Symlink ----------
info "Buat symlink..."
mkdir -p "$USR_BIN"
ln -sf "$DEST/bin/kali-motd" "$USR_BIN/kali-motd"
ok "Symlink -> $USR_BIN/kali-motd"

# ---------- 5. Backup .bashrc ----------
if [ -f "$BASHRC" ]; then
  cp "$BASHRC" "$BASHRC.backup.$(date +%s)"
  ok "Backup .bashrc -> .bashrc.backup.$(date +%s)"
fi

# ---------- 6. Matikan banner bawaan ----------
[ -f "$HOME/.hushlogin" ] || touch "$HOME/.hushlogin"
ok "hushlogin aktif"

# ---------- 7. Tulis .bashrc (append, bukan overwrite) ----------
# Hapus blok lama dulu kalau ada (idempotent)
if [ -f "$BASHRC" ]; then
  python3 - "$BASHRC" "$MARK_START" "$MARK_END" 2>/dev/null <<'PYEOF' || true
import sys, re
path, s, e = sys.argv[1], sys.argv[2], sys.argv[3]
with open(path) as fh:
    content = fh.read()
pat = re.compile(re.escape(s) + r".*?" + re.escape(e), re.DOTALL)
new = pat.sub("", content)
new = re.sub(r"\n\n\n+", "\n\n", new)
with open(path, "w") as fh:
    fh.write(new)
PYEOF
fi

# Append blok baru
cat >> "$BASHRC" << 'BLOK'

# >>> AUTODEV-TERMUX-BEAUTIFY >>>
# ==== Termux Kali Linux ====
export KALI_TERMUX="$HOME/.kali-termux"

# Tampilkan kotak info ala Kali Linux saat buka sesi interaktif (sekali)
if [[ "$-" == *i* ]] && [ -z "$AUTODEV_KALI" ]; then
  export AUTODEV_KALI=1
  clear
  [ -x "$KALI_TERMUX/bin/kali-motd" ] && "$KALI_TERMUX/bin/kali-motd"
fi

# ====== KOTAK TIDAK HILANG SAAT CLEAR ======
kali_show() {
  [ -x "$KALI_TERMUX/bin/kali-motd" ] && "$KALI_TERMUX/bin/kali-motd"
}
clear() {
  command clear
  kali_show
}
if [[ "$-" == *i* ]]; then
  bind '"\C-l": "\C-a\C-k clear\C-m"' 2>/dev/null
fi

# Ketik "login" -> tampilkan lagi kotak info
login() {
  command clear
  kali_show
}

# ====== Prompt twoline ala Kali Linux (┌──(kali㉿kali)-[~] / └─$) ======
_kl_ps1_cmd() {
  local exit_code=$? path gb gitprompt symbol
  path=$(pwd | sed "s|^$HOME|~|")
  gb=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
  [ -n "$gb" ] && gitprompt="\[\e[38;5;113m\][\[\e[1;38;5;75m\]$gb\[\e[0m\]\[\e[38;5;113m\]]"
  if [ "$EUID" -eq 0 ]; then symbol="\[\e[38;5;196m\]#"; else symbol="\[\e[38;5;113m\]$"; fi
  local err=""; [ "$exit_code" -ne 0 ] && err="\[\e[38;5;203m\] ✗\[\e[0m\]"
  PS1="\[\e[1;38;5;113m\]┌──\[\e[0m\]\[\e[38;5;113m\](\[\e[0m\]\[\e[1;38;5;75m\]kali\[\e[0m\]\[\e[38;5;113m\]㉿\[\e[0m\]\[\e[1;38;5;75m\]kali\[\e[0m\]\[\e[38;5;113m\])-\[\e[0m\]\[\e[38;5;113m\][\[\e[1;38;5;75m\]$path\[\e[0m\]\[\e[38;5;113m\]]\[\e[0m\]${gitprompt}\n"
  PS1+="\[\e[1;38;5;113m\]└─\[\e[0m\]${symbol}${err} "
}
PROMPT_COMMAND="_kl_ps1_cmd"
# <<< AUTODEV-TERMUX-BEAUTIFY <<<
BLOK

ok ".bashrc ditulis (append)"

# ---------- 8. Selesai ----------
echo ""
echo "================================="
echo "✅ Install selesai!"
echo ""
echo "   Script aman di: $DEST/bin/kali-motd"
echo "   Folder clone TIDAK dihapus."
echo ""
echo "   Restart Termux atau: source ~/.bashrc"
echo ""
