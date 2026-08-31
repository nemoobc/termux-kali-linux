# termux-kali-linux 🐉
### Bikin Termux kamu tampil keren ala Kali Linux — tanpa ribet, tanpa dependency berat.

![Made with Bash](https://img.shields.io/badge/Made%20with-Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Termux-green?style=flat-square&logo=linux&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)
![Stars](https://img.shields.io/github/stars/nemoobc/termux-kali-linux?style=flat-square)
![Repo Size](https://img.shields.io/github/repo-size/nemoobc/termux-kali-linux?style=flat-square)

> **Ubah tampilan awal Termux jadi identik dengan Kali Linux.** Saat sesi dibuka, terminal langsung menampilkan **kotak info sistem ala MOTD Kali** beserta **prompt dua baris khas Kali** (`┌──(kali㉿kali)-[~]` / `└─$`). Semua murni **Bash + ANSI** — ringan, cepat, dan tanpa dependency tambahan.

---

## 🏆 Hasilnya

![Tampilan Termux Kali](https://i.ibb.co.com/mC92ZrGF/Screenshot-20260829-121812-Termux.jpg)

---

## ✨ Fitur

- 🟢 **Kotak info ala Kali** — tampil otomatis setiap sesi dibuka
- 🟢 **Prompt dua baris khas Kali** — `┌──(kali㉿kali)-[~]` + `└─$`
- 🟢 **Perintah `login`** — munculkan ulang kotak kapan pun
- 🟢 **Rapi & sejajar** — box-drawing Unicode yang konsisten
- 🟢 **Ringan** — 100% Bash + ANSI, nol dependency
- 🟢 **Banner bawaan dimatikan** — "Welcome to Termux" hilang otomatis

---

## 🧰 Persyaratan

- Android dengan **Termux** terpasang
- Koneksi internet (untuk install)

---

## 🚀 Instalasi

### Cara 1 — Bash (satu baris)

```bash
bash <(curl -sL https://raw.githubusercontent.com/nemoobc/termux-kali-linux/main/autodev-kicker.sh)
```

### Cara 2 — Curl (satu baris)

```bash
curl -sL https://raw.githubusercontent.com/nemoobc/termux-kali-linux/main/autodev-kicker.sh | bash
```

> Keduanya sama — pilih mana yang nyaman.

### Muat ulang / selesai

```bash
source ~/.bashrc        # atau tutup & buka Termux
```

> Installer otomatis backup `.bashrc` lama sebelum edit.

---

## 🖥️ Penggunaan

| Aksi | Hasil |
|------|-------|
| Buka Termux | Kotak info ala Kali tampil otomatis |
| Ketik `login` | Layar bersih → kotak info tampil lagi |
| Ctrl+L / tombol clear | Clear + kotak muncul lagi |

---

## 📁 Struktur Proyek

```
termux-kali-linux/
├── bin/
│   └── kali-motd        # Kotak info ala Kali Linux
├── autodev-kicker.sh    # Installer
├── uninstall.sh         # Uninstaller
├── README.md            # Dokumentasi
├── LICENSE              # MIT License
└── .gitignore
```

### Struktur Setelah Install

```
~/.kali-termux/
└── bin/
    └── kali-motd          ← script utama (aman, nggak terpengaruh hapus folder)

/data/data/com.termux/files/usr/bin/
└── kali-motd              ← symlink ke ~/.kali-termux/bin/kali-motd

~/.bashrc                  ← config prompt + auto-show
~/.hushlogin              ← matikan MOTD bawaan Termux
```

---

## 🗑️ Uninstall

```bash
# Download uninstall.sh lalu jalankan:
curl -sL https://raw.githubusercontent.com/nemoobc/termux-kali-linux/main/uninstall.sh | bash

# Atau jika masih punya clone:
bash uninstall.sh
```

---

## 💬 Catatan

- Tool ini **murni menampilkan** — tidak mengubah isi/pengaturan sistem.
- Kalau ada info sensitif di screenshot, hapus/regenerate sendiri.

---

## 📄 Lisensi

Dilisensikan di bawah **MIT License** — bebas dipakai, dimodifikasi, dan disebarluaskan.

---

<p align="center">
  <sub>Dibuat dengan ❤️ untuk komunitas Termux · silakan ⭐ kalau suka!</sub>
</p>
