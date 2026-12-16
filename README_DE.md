<h1 align="center">Kernel Upgrade (v4.8.2)</h1>

<p align="center"><img src="assets/kernel_upgrade.png" width="128" alt="Kernel Upgrade"></p>

<p align="center"><a href="README.md">🇺🇸 Switch to English version</a></p>

Ein vollautomatisches Bash-Skript mit grafischer Oberfläche zum Kompilieren, Installieren und Signieren eines aktuellen Mainline-Linux-Kernels. Es integriert die für Waydroid nötigen Kernel-Features, entfernt alte Kernel-Reste und kümmert sich um die UEFI-Secure-Boot-Signierung.

![Kernel Upgrade GUI](assets/screenshot.png)

## 🚀 Features

- **🖥️ Grafische Oberfläche (`kernel_upgrade_gui`):** GTK4/libadwaita-App mit Versionsauswahl von kernel.org, Systemstatus (Secure Boot, MOK, Autosign), Kernel-Verwaltung und Live-Protokoll samt Fortschritt. Passwortabfragen (sudo, MOK) erscheinen direkt in der App.

- **🌐 OTA Auto-Updater:** Prüft bei jedem Start das GitHub-Repository. Skript, GUI und Icon werden gemeinsam aktualisiert: Alles wird erst heruntergeladen und geprüft, dann atomar ausgetauscht, und dein Befehl läuft ohne Unterbrechung weiter. Es wird nie auf eine ältere Version zurückgestuft. Die GUI zeigt ein verfügbares Update in der Kopfleiste und als Banner an, installiert es mit einem Klick und bietet danach ihren Neustart an.

- **📦 Systemweite Integration (`--install-system`):** Installiert Skript und GUI nach `~/.scripts`, trägt den Pfad in `~/.bashrc` ein, legt einen Eintrag im Anwendungsmenü samt Icon an und aktiviert die Tab-Vervollständigung.

- **Vollautomatisch:** Lädt den gewünschten Kernel von `kernel.org` (stable, longterm, mainline oder feste Version), prüft die SHA256-Prüfsumme, konfiguriert, baut und installiert ihn.

- **🌏 Schnelle Downloads in China:** Von Festland-China aus ist kernel.org oft sehr langsam. Auf chinesischen Systemen (Sprache `zh_CN` oder eine chinesische Zeitzone) kommen die Quellen von einem Spiegel in China (TUNA, USTC oder Aliyun), bei Problemen automatisch von kernel.org. Die Prüfsumme kommt immer von kernel.org. Der Server lässt sich mit `--mirror` oder in der GUI wählen.

- **Waydroid Ready:** Integriert automatisch ein `.config`-Fragment für **Binder/BinderFS** und **NTSYNC**. Ein eigenes Fragment kann unter `~/.config/kernel_upgrade/config-fragment` abgelegt werden.

- **🧩 Kernel-Konfigurations-Editor:** Kernel-Optionen in einem übersichtlich gruppierten Editor ändern (GUI-Seite „Konfiguration“) oder im Terminal (`--edit-config`, `make menuconfig`). Ausgangspunkt ist die Konfiguration des Distributions-Kernels, ergänzt durch `make olddefconfig` für die neue Kernel-Version; Optionen, die in dieser Version neu sind oder von `olddefconfig` gesetzt wurden, sind markiert. Suche, Filter und die Hilfetexte des Kernels sind dabei. Deine Änderungen landen im Konfigurations-Fragment, das jeder Bau einmischt; `--check-config` (oder „Prüfen“ in der GUI) zeigt, welche Einträge tatsächlich wirken.

<p align="center"><img src="assets/screenshot_config.png" width="720" alt="Kernel-Konfigurations-Editor"></p>

- **Secure Boot & DKMS Support:** Automatisierte MOK-Generierung (Machine Owner Key), Registrierungsprüfung und Signierung der Kernel-Images (`sbsign`). Die Schlüssel liegen als PEM und DER unter `/var/lib/shim-signed/mok/`, sodass auch DKMS-Module (z. B. DisplayLink `evdi`) signiert werden.

- **🔄 Intelligente Versionsprüfung:** Erkennt, ob der Ziel-Kernel bereits läuft oder installiert ist, und schlägt Alternativen vor. Bereits gebaute Pakete werden wiederverwendet statt neu kompiliert.

- **🧹 Saubere Bereinigung (`--purge-custom`, `--cleanup`):** Eigene Kernel werden zuverlässig am Paket-Ursprung erkannt, nicht am Namen. Entfernt werden Pakete, Module, Header, Debug-Symbole, verwaiste Verzeichnisse und alte Build-Reste. Dazu kommen Header, Tools und Konfigurationsreste von Distributions-Kerneln, die nicht mehr installiert sind (Update-Manager markieren sie als manuell installiert, deshalb behält `apt autoremove` sie). Das gilt bei jeder Bereinigung, ist standardmäßig an und lässt sich mit `--no-purge-orphans` oder in der GUI abschalten. Installierte Distributions-Kernel werden nie angefasst.

- **🔁 Sicherheits-Neustart:** Läuft ein Custom-Kernel, startet das System einmalig per `grub-reboot` in den Distributions-Kernel, bereinigt und setzt den Build nach dem Login automatisch fort (im Terminal oder in der GUI). Alles, was Internet braucht (Versionsabfrage, Kernel-Download mit Prüfsumme, Abhängigkeiten), wird **vor** dem Neustart erledigt – der Bau läuft danach sofort weiter, auch wenn das WLAN noch verbindet. Ein Abbruch im Countdown nimmt alles wieder zurück. Mit `--no-reboot` lässt sich der Neustart überspringen.

- **💾 Speicherbedarf:** Bevor etwas heruntergeladen wird, zeigen Skript und GUI, wie viel Platz Download & Bau, Installation und `/boot` ungefähr brauchen und wie viel frei ist; Bereiche auf demselben Laufwerk werden zusammengezählt. Reicht der Platz nicht, hält das Skript an und fragt nach.

- **📁 Wählbarer Bauordner:** Gebaut wird, wo Platz ist (`--build-dir` oder in der GUI). Ein nicht leerer Ordner wird nie geleert; der Bau nutzt dann einen eigenen Unterordner `kernel_upgrade_build`.

- **⚙️ Gespeicherte Einstellungen:** Die GUI merkt sich deine Auswahl (Bauordner, Jobs, Bereinigung, Debug-Paket …) in `~/.config/kernel_upgrade/kernel_upgrade.conf`. Das Skript liest dieselbe Datei, Kommandozeilen-Optionen haben Vorrang.

- **Autosign-Integration:** Installiert einen Post-Install-Hook, der zukünftige Kernel automatisch signiert.

- **Mehrsprachig:** Skript und GUI folgen der Systemsprache: Englisch, Deutsch, Französisch, Spanisch, Italienisch, Portugiesisch (Brasilien), Polnisch, Russisch, Chinesisch (vereinfacht) und Japanisch. Alle Texte sind englisch und werden über einen gemeinsamen gettext-Katalog übersetzt; ohne Katalog bleibt alles englisch.

## 🛠 Voraussetzungen

- Ein Debian-basiertes System (Ubuntu, Linux Mint, Debian, …) mit GRUB
- Internetverbindung und Root-Rechte (via `sudo`) – das Skript selbst **nicht** mit `sudo` starten
- Rund 45 GB freier Speicher für den Build
- Für die GUI: GTK 4 und libadwaita ≥ 1.5 (Ubuntu 24.04, Linux Mint 22, Debian 13 oder neuer)

Build-Abhängigkeiten installiert das Skript automatisch via `apt`.

## 📦 Installation & Nutzung

```bash
curl -fsSL https://raw.githubusercontent.com/SoulInfernoDE/compile-kernel-from-source/waydroid/kernel_upgrade | bash
```

Das war's: Skript und GUI sind nach `~/.scripts` installiert. Öffne ein neues Terminal und starte `kernel_upgrade`, oder öffne **Kernel Upgrade** im Anwendungsmenü.

## ⚙️ Parameter & Optionen

```
Bauen
--kernelversion VER     Version erzwingen (z. B. 6.12.1) oder Kanal: stable | longterm | mainline
--jobs N                Anzahl paralleler Build-Jobs (Standard: alle Kerne)
--build-dir DIR         Bauordner (Standard: ~/Downloads/kernel_upgrade_build)
--mirror NAME           Download-Server: auto (Standard), kernel.org, tuna, ustc,
                        aliyun oder eine eigene URL
--no-reboot             Kein Sicherheits-Neustart; baut im laufenden Custom-Kernel
--purge-custom          Löscht alte Custom-Kernel samt Resten
--purge-orphans         Bei Bereinigungen zusätzlich verwaiste Pakete alter
                        Distributions-Kernel entfernen (Standard: an)
--no-purge-orphans      Verwaiste Pakete nicht entfernen
--with-dbg              Installiert zusätzlich das (große) Debug-Paket
--keep-source           Quellbaum nach erfolgreichem Build behalten
--install-only          Vorhandene fertige Pakete nur installieren, nicht bauen
--ignore-space          Trotz zu wenig Speicherplatz (laut Schätzung) fortfahren
-y, --yes               Alle Rückfragen mit dem Standard beantworten
--no-autosign           Autosign-Hook nicht installieren
--dry-run               Zeigt nur, was passieren würde

Verwalten
--list                  Installierte Kernel und verfügbare Versionen anzeigen
--remove VER            Einen einzelnen Custom-Kernel entfernen
--cleanup               Nur bereinigen, kein Build
--signonly [VER]        Nur einen vorhandenen Kernel in /boot signieren
--installautosign       Installiert/aktualisiert den Autosign-Hook
--uninstallautosign     Entfernt den Autosign-Hook und optional die Schlüssel
--install-system        Installiert Skript, GUI und Icon
--update / --no-update  Skript und GUI jetzt aktualisieren / Update-Prüfung überspringen
--update-check          Nur melden, ob ein Update vorliegt (JSON)
--version, -h, --help   Version bzw. Hilfe anzeigen

Kernel-Konfiguration
--edit-config           Kernel-Optionen im Terminal bearbeiten (make menuconfig);
                        Änderungen landen im Konfigurations-Fragment
--check-config          Zeigen, welche Einträge des Fragments wirksam sind
--prepare-config        Nur Quellen und Daten für den GUI-Editor vorbereiten
```

Umgebungsvariablen: `KU_BUILD_DIR` (Build-Verzeichnis), `KU_LOCALVERSION` (Suffix, Standard `-waydroid`), `KU_NO_UPDATE=1`, `KU_NET_WAIT` (Wartezeit auf das Netzwerk in Sekunden, Standard 60).

**Einstellungsdatei** `~/.config/kernel_upgrade/kernel_upgrade.conf` (schreibt die GUI, liest das Skript; Kommandozeilen-Optionen haben Vorrang):

```
BUILD_DIR=/mnt/data/kernel
JOBS=0              # 0 = alle Kerne
WITH_DBG=false
KEEP_SOURCE=false
PURGE_CUSTOM=false
PURGE_ORPHANS=true
AUTOSIGN=true
SAFETY_REBOOT=true
MIRROR=auto        # auto | kernel.org | tuna | ustc | aliyun | https://…
```

## 🌐 Übersetzungen

Alle Meldungen von Skript und GUI sind englische Text-Schlüssel. Die Übersetzungen liegen in `po/<sprache>.po` und werden nach `locale/<sprache>/LC_MESSAGES/kernel_upgrade.mo` kompiliert; `--install-system` und das Auto-Update kopieren die kompilierten Kataloge nach `~/.local/share/locale/`. Die Sprache wählt gettext wie üblich (`LANGUAGE`, `LC_ALL`, `LC_MESSAGES`, `LANG`).

Nach Textänderungen den Katalog aktualisieren (braucht das Paket `gettext`):

```bash
po/update-catalog.sh
```

Außer Deutsch wurden die Übersetzungen maschinell erstellt und noch nicht von Muttersprachlern geprüft; Korrekturen sind willkommen.

Das Skript listet alle noch nicht übersetzten Meldungen auf. Für eine neue Sprache `po/de.po` nach `po/<sprache>.po` kopieren, übersetzen und die Sprache in `po/update-catalog.sh` (`LANGS`) und in `kernel_upgrade` (`CATALOG_LANGS`) eintragen.

## 🔐 Secure Boot Hinweis

Beim ersten Durchlauf erzeugt das Skript auf Wunsch neue MOK-Schlüssel und fragt nach einem Einmal-Passwort.

1. Starte das System nach Abschluss des Skripts neu.
2. Wähle im blauen MOK-Manager: Enroll MOK → Continue → Yes → Passwort eingeben → Reboot.

Der neue Kernel kann nun sicher gebootet werden.

## 📂 Dateistruktur

| Pfad | Zweck |
| --- | --- |
| `~/.scripts/` | Installationsort von `kernel_upgrade` und `kernel_upgrade_gui` |
| `~/Downloads/kernel_upgrade_build/` | Standard-Bauordner: Quellen, Build-Log und fertige `.deb`-Pakete |
| `~/.config/kernel_upgrade/kernel_upgrade.conf` | Gespeicherte Einstellungen von GUI und Skript |
| `~/.mok_keys/` | Deine privaten UEFI-Schlüssel (PEM und DER) |
| `/var/lib/shim-signed/mok/` | System-Pfad der Schlüssel für `sbsign`, `dkms` und `kmodsign` |
| `/etc/kernel/postinst.d/sign_kernel_images` | Autosign-Hook |
| `~/.config/kernel_upgrade/config-fragment` | Eigenes Konfigurations-Fragment (schreibt der Konfigurations-Editor) |
| `<Bauordner>/config-editor/` | Daten des Konfigurations-Editors: Distributions-, Basis- und Gesamt-Konfiguration |
| `~/.local/share/locale/<sprache>/LC_MESSAGES/kernel_upgrade.mo` | Installierte Übersetzungskataloge |
