# Anleitung: Dev-PC mit Ubuntu 24.04 + Sway einrichten

Stand: 2026-12-04

Diese Anleitung beschreibt, wie ein neuer Entwickler-PC eingerichtet wird. Am
Ende ist er gleich aufgesetzt wie der Referenz-PC von Szymon. Die Befehle sind
erklärt, damit du verstehst, was sie tun, und sie nicht nur abtippst.

Weiterführende Dokumente in diesem Repo (auf Englisch):

- `README.md`: wie der Desktop funktioniert, alle Tastenkürzel
- `CHANGES.md`: alles, was sich von einer Standard-Ubuntu-Installation unterscheidet
- `CLONE.md`: Kurzfassung der Einrichtung, Details zur Festplattenverschlüsselung

---

## Überblick

| Was | Wozu |
|---|---|
| **Ubuntu 24.04 LTS** | Linux-Distribution. „LTS“ = Long Term Support, bekommt jahrelang Updates |
| **Sway** | Desktop statt Ubuntus Standard-Desktop GNOME. Ein *Tiling Window Manager*: ordnet Fenster automatisch nebeneinander an, wird vor allem per Tastatur bedient. Eingerichtet mit GNOME-ähnlichen Tastenkürzeln und dunklem Theme. GNOME bleibt als Reserve installiert |
| **Entwicklerwerkzeuge** | Compiler, Docker, VS Code, Yocto-Abhängigkeiten |
| **Festplattenverschlüsselung** | Beim Start wird ein Passwort abgefragt |

## Ein paar Grundbegriffe

| Begriff | Bedeutung |
|---|---|
| Terminal | Textfenster für Befehle. In Ubuntu: Ctrl+Alt+T |
| `sudo` | Führt einen Befehl als Administrator (root) aus, fragt nach deinem Passwort |
| `apt` / `apt-get` | Paketverwaltung: installiert Programme aus den offiziellen Ubuntu-Quellen |
| Paket | Ein installierbares Programm bzw. eine Bibliothek |
| Snap | Zweites Paketformat von Ubuntu, installiert mit `sudo snap install ...` |
| `~` | Das Home-Verzeichnis des Benutzers, z. B. `/home/<benutzer>` |
| tty / Textkonsole | Bildschirm nur mit Text, ohne grafische Oberfläche. Wechseln mit Ctrl+Alt+F1 … F6 |
| LUKS | Linux-Standard für Festplattenverschlüsselung |
| TPM | Sicherheitschip im PC, kann Schlüssel speichern |

Tipp: Zu fast jedem Befehl gibt es eine Hilfe: `man <befehl>` (Beenden mit `q`)
oder `<befehl> --help`.

---

## Schritt 1: Ubuntu 24.04 installieren

1. Ubuntu 24.04 Desktop vom USB-Stick installieren.
2. Bei *Disk setup* / *Festplatte einrichten*:
   **Advanced features → Use LVM and encryption** wählen und eine
   Festplatten-Passphrase setzen.
3. ⚠️ **Nicht** *„Hardware-backed (TPM) full disk encryption“* wählen. Damit
   entsperrt sich die Festplatte beim Start automatisch über den TPM-Chip, und
   genau das wollen wir auf diesen PCs nicht.

Nach der Installation: System aktualisieren.

```sh
sudo apt update          # Paketlisten neu laden
sudo apt upgrade -y      # alle installierten Pakete aktualisieren
```

## Schritt 2: Domäne beitreten

Damit sich die Entwickler mit ihrem Firmenkonto anmelden können.

```sh
sudo apt install -y realmd sssd sssd-tools adcli krb5-user oddjob-mkhomedir
sudo realm join -U <admin-benutzer> <domäne>
sudo pam-auth-update --enable mkhomedir
```

- `realm join` nimmt den PC in die Active-Directory-Domäne auf.
- `pam-auth-update --enable mkhomedir` legt das Home-Verzeichnis automatisch
  an, wenn sich jemand zum ersten Mal anmeldet.
- Benutzername und Domäne bekommst du von Szymon.

## Schritt 3: Desktop einrichten (automatisch)

Als der **Benutzer, der den PC später verwendet**, anmelden (nicht als root),
dann:

```sh
sudo apt install -y git
git clone <repo-URL>
cd ubuntu-with-swaywm
./install.sh
sudo systemctl set-default multi-user.target
```

- `git clone` lädt dieses Repo herunter.
- `install.sh` installiert die Desktop-Pakete (Liste unten), kopiert die
  Konfigurationsdateien aus `home/` ins Home-Verzeichnis und setzt
  Hintergrundbild und Theme. Bestehende Dateien werden vorher als
  `<datei>.bak-<datum>` gesichert.
  **Lies das Skript, bevor du es ausführst.** Es ist kurz und kommentiert.
- `systemctl set-default multi-user.target` lässt den PC in eine Textanmeldung
  starten statt in die grafische. Nach der Anmeldung auf tty1–tty5 startet Sway
  automatisch (das steht in `~/.profile`). tty6 (Ctrl+Alt+F6) bleibt eine
  normale Textkonsole für Notfälle.
  Rückgängig machen: `sudo systemctl set-default graphical.target`

Hinweis: Die Konfigurationsdateien landen nur beim Benutzer, der `install.sh`
ausführt. Für jeden weiteren Benutzer des PCs muss das Skript unter dessen
Konto nochmals laufen.

## Schritt 4: Neuerer Kernel (HWE)

```sh
sudo apt install -y linux-generic-hwe-24.04
```

HWE = Hardware Enablement. Ein neuerer Linux-Kernel mit besserer Unterstützung
für aktuelle Hardware. Wird nach dem nächsten Neustart aktiv.

## Schritt 5: Entwicklerwerkzeuge

### Basis- und Build-Werkzeuge

```sh
sudo apt install -y openssh-server curl wget git vim htop net-tools \
    build-essential cmake ninja-build pkg-config python3-pip python3-venv
```

### Yocto-Abhängigkeiten

Yocto verwenden wir, um Embedded-Linux-Images zu bauen.

```sh
sudo apt install -y chrpath cpio debianutils diffstat file gawk gcc iputils-ping \
    libacl1 liblz4-tool locales python3 python3-git python3-jinja2 python3-pexpect \
    python3-subunit python3-websockets socat texinfo unzip xz-utils zstd
```

(Diese Liste stammt aus der offiziellen Yocto-Dokumentation. Mit Szymon prüfen,
ob sie zur verwendeten Yocto-Version passt.)

### Docker

Docker führt Software in isolierten Containern aus.

```sh
sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker <benutzer>
```

`usermod -aG docker` fügt den Benutzer der Gruppe `docker` hinzu, damit er
Docker ohne `sudo` verwenden kann. Gilt erst nach Ab- und wieder Anmelden.

### Snaps

```sh
sudo snap install code --classic     # VS Code
sudo snap install bitwarden          # Passwortmanager
```

`--classic` erlaubt dem Snap vollen Zugriff aufs System (braucht VS Code).

### Claude Code

Kommt aus einem eigenen apt-Repository. Wird zusammen mit Szymon eingerichtet.

### Fuel-Toolchain und .NET

Werden ins Home-Verzeichnis des jeweiligen Benutzers installiert
(`~/.fuelup`, `~/.dotnet`). Das machen wir zusammen mit dem Entwickler.

## Schritt 6: Neustart

```sh
sudo reboot
```

---

## Was du NICHT tun sollst

- **Nicht installieren:** `clevis`, `clevis-luks`, `clevis-tpm2`,
  `clevis-initramfs`, `tpm2-tools`. Diese entsperren die Festplatte
  automatisch über den TPM-Chip. Der Referenz-PC hat sie, die neuen PCs nicht.
- **Nicht kopieren:** `~/.ssh` und `~/.gitconfig` von anderen Benutzern. Das
  sind persönliche Schlüssel und Einstellungen.
- **Keine Festplatte klonen** (dd, Clonezilla). Ein Image enthält den
  Verschlüsselungsschlüssel, die Machine-ID und die SSH-Schlüssel des
  Referenz-PCs. Immer frisch installieren. Details in `CLONE.md`.

---

## Kontrolle

| Prüfung | Erwartet |
|---|---|
| PC neu starten | Passwortabfrage für die Festplatte |
| Danach | Textanmeldung; nach Anmeldung mit Domänenkonto startet Sway |
| `dpkg -l \| grep -E 'clevis\|tpm2-tools'` | Keine Ausgabe |
| `uname -r` | Kernelversion, sollte neuer sein als vor Schritt 4 |
| `docker run hello-world` (ohne `sudo`, nach neuer Anmeldung) | „Hello from Docker!“ |
| `realm list` | Zeigt die Firmendomäne |

`dpkg -l` listet installierte Pakete auf, `grep` filtert die Ausgabe.

Falls Sway nicht startet: Ctrl+Alt+F6 → anmelden → Log ansehen mit
`less ~/.local/state/sway.log` (Beenden mit `q`).

---

## Paketliste

### Desktop (installiert `install.sh`)

| Paket | Zweck |
|---|---|
| `sway`, `swaybg`, `sway-backgrounds` | Desktop und Hintergrundbild |
| `swayidle`, `swaylock` | Standby nach 1 h, Bildschirmsperre (manuell mit Super+L) |
| `foot` | Terminal (für yazi mit Bildvorschau) |
| `waybar`, `fonts-font-awesome` | Untere Leiste und ihre Icons |
| `fuzzel` | App-Starter und Energiemenü |
| `mako-notifier`, `libnotify-bin` | Benachrichtigungen |
| `grim`, `slurp`, `wl-clipboard`, `jq` | Screenshots und Zwischenablage |
| `cliphist` | Verlauf der Zwischenablage (Super+V) |
| `brightnessctl`, `playerctl`, `wireplumber` | Helligkeits-, Medien- und Lautstärketasten |
| `btop`, `lsd`, `lm-sensors` | Systemmonitor, schöneres `ls`, Temperatursensoren |
| `fzf`, `fd-find`, `ripgrep` | Unscharfe Suche, Datei- und Textsuche im Terminal |
| `ffmpegthumbnailer`, `poppler-utils`, `7zip`, `imagemagick` | Vorschauen und Archive in yazi |
| `gnome-terminal`, `nautilus`, `gnome-text-editor`, `gnome-control-center` | Terminal, Dateimanager, Editor, Einstellungen |
| `yaru-theme-gtk`, `yaru-theme-icon` | Theme und Icons |
| `xdg-desktop-portal-wlr` | Bildschirmfreigabe u. Ä. unter Wayland |
| `yazi` (Snap) | Terminal-Dateimanager (Super+Y) |

### System (von Hand)

| Paket | Zweck |
|---|---|
| `realmd`, `sssd`, `sssd-tools`, `adcli`, `krb5-user`, `oddjob-mkhomedir` | Anmeldung mit Firmenkonto (Active Directory) |
| `linux-generic-hwe-24.04` | Neuerer Kernel |
| `openssh-server` | Fernzugriff per SSH |

### Entwicklung (von Hand)

| Paket | Zweck |
|---|---|
| `curl`, `wget`, `git`, `vim`, `htop`, `net-tools` | Basiswerkzeuge |
| `build-essential`, `cmake`, `ninja-build`, `pkg-config` | C/C++ kompilieren |
| `python3-pip`, `python3-venv` | Python-Pakete und virtuelle Umgebungen |
| Yocto-Liste (siehe Schritt 5) | Embedded-Linux-Images bauen |
| `docker.io`, `docker-compose-v2` | Container |
| `code` (Snap) | VS Code |
| `bitwarden` (Snap) | Passwortmanager |
| `claude-code` (eigenes apt-Repo) | KI-Programmierassistent |
| Fuel-Toolchain, .NET (pro Benutzer) | Projektspezifische Werkzeuge |
