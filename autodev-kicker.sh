#!/data/data/com.termux/files/usr/bin/bash
# =====================================================================
# termux-kali-linux / Installer
# Satu kali jalan, selesai. Kotak aman di ~/.kali-termux
#
# Usage: bash autodev-kicker.sh
# =====================================================================

set -e

DEST="$HOME/.kali-termux"
USR_BIN="/data/data/com.termux/files/usr/bin"
BASHRC="$HOME/.bashrc"

echo "🔧 Termux Kali Linux Installer"
echo "================================="

# --- 1. Buat folder aman ---
mkdir -p "$DEST/bin"

# --- 2. Copy kali-motd ---
cp "$HOME/termux-kali-linux/bin/kali-motd" "$DEST/bin/kali-motd"
chmod +x "$DEST/bin/kali-motd"
echo "✓ kali-motd -> $DEST/bin/kali-motd"

# --- 3. Symlink biar bisa dipanggil dari mana aja ---
ln -sf "$DEST/bin/kali-motd" "$USR_BIN/kali-motd"
echo "✓ symlink -> $USR_BIN/kali-motd"

# --- 4. Matikan banner bawaan Termux ---
[ -f "$HOME/.hushlogin" ] || touch "$HOME/.hushlogin"
echo "✓ hushlogin aktif"

# --- 5. Tulis .bashrc bersih (sekali, idempotent) ---
cat > "$BASHRC" << 'EOF'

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
EOF
echo "✓ .bashrc ditulis ulang"

# --- 6. Bersihkan folder lama + install.sh bekas ---
rm -rf "$HOME/termux-kali-linux"
rm -f "$HOME/install.sh"
echo "✓ folder termux-kali-linux & install.sh dihapus"

echo ""
echo "================================="
echo "✅ Selesai! Semua sudah pindah ke: $DEST/bin/kali-motd"
echo "   Sekarang aman hapus folder apapun."
echo "   Restart Termux atau ketik: source ~/.bashrc"
