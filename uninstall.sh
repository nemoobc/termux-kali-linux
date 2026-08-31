#!/data/data/com.termux/files/usr/bin/bash
# =====================================================================
# termux-kali-linux / Uninstaller
# Bersihkan semua yang di-install.
#
# Usage: bash uninstall.sh
# =====================================================================

set -e

DEST="$HOME/.kali-termux"
USR_BIN="/data/data/com.termux/files/usr/bin"
BASHRC="$HOME/.bashrc"
MARK_START="# >>> AUTODEV-TERMUX-BEAUTIFY >>>"
MARK_END="# <<< AUTODEV-TERMUX-BEAUTIFY <<<"

RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

info()  { printf "${CYAN}▶ %s${NC}\n" "$1"; }
ok()    { printf "${GREEN}✓ %s${NC}\n" "$1"; }

echo ""
echo "🗑️  Termux Kali Linux Uninstaller"
echo "================================="
echo ""

# --- 1. Hapus folder install ---
if [ -d "$DEST" ]; then
  rm -rf "$DEST"
  ok "Hapus $DEST"
else
  info "$DEST tidak ada, skip"
fi

# --- 2. Hapus symlink ---
if [ -L "$USR_BIN/kali-motd" ]; then
  rm -f "$USR_BIN/kali-motd"
  ok "Hapus symlink $USR_BIN/kali-motd"
fi

# --- 3. Hapus blok dari .bashrc ---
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
  ok "Blok AUTODEV dihapus dari .bashrc"
fi

# --- 4. Hapus backup (tanya dulu) ---
BACKUPS=("$BASHRC".backup.*)
if [ -e "${BACKUPS[0]}" ]; then
  echo ""
  read -rp "Hapus backup .bashrc? (y/n): " choice
  if [ "$choice" = "y" ] || [ "$choice" = "Y" ]; then
    rm -f "$BASHRC".backup.*
    ok "Backup .bashrc dihapus"
  else
    info "Backup dipertahankan"
  fi
fi

# --- 5. Pulihkan hushlogin ---
if [ -f "$HOME/.hushlogin" ]; then
  rm -f "$HOME/.hushlogin"
  ok "hushlogin dihapus (banner Termux aktif lagi)"
fi

echo ""
echo "================================="
echo "✅ Uninstall selesai!"
echo "   Restart Termux atau: source ~/.bashrc"
echo ""
