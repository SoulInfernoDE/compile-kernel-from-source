<h1 align="center">Kernel Upgrade (v4.8.1)</h1>

<p align="center"><img src="assets/kernel_upgrade.png" width="128" alt="Kernel Upgrade"></p>

<p align="center"><a href="README_DE.md">🇩🇪 Wechseln zur deutschen Version</a></p>

A fully automated bash script with a graphical front end to compile, install, and sign current mainline Linux kernels. It integrates the kernel features Waydroid needs, cleans up old kernel remnants, and takes care of UEFI Secure Boot signing.

![Kernel Upgrade GUI](assets/screenshot_en.png)

## 🚀 Features

- **🖥️ Graphical interface (`kernel_upgrade_gui`):** GTK4/libadwaita app with version selection from kernel.org, system status (Secure Boot, MOK, autosign), kernel management and a live log with progress. Password prompts (sudo, MOK) appear right inside the app.

- **🌐 OTA Auto-Updater:** Checks the GitHub repository on every start. Script, GUI and icon are updated together: everything is downloaded and validated first, then swapped in atomically, and your command resumes instantly. It never downgrades to an older version. The GUI shows an available update in its header bar and a banner, installs it with one click and offers to restart itself.

- **📦 Global Integration (`--install-system`):** Installs script and GUI to `~/.scripts`, configures your `~/.bashrc` PATH, adds an application menu entry with icon, and activates tab completion.

- **Fully Automated:** Downloads the requested kernel from `kernel.org` (stable, longterm, mainline or a fixed version), verifies the SHA256 checksum, configures, builds, and installs it.

- **🌏 Fast Downloads in China:** kernel.org is often very slow from mainland China. On Chinese systems (language `zh_CN` or a China time zone) the sources are loaded from a mirror in China (TUNA, USTC or Aliyun), falling back to kernel.org automatically. The checksum is always taken from kernel.org. The server can be chosen with `--mirror` or in the GUI.

- **Waydroid Ready:** Automatically merges a `.config` fragment for **Binder/BinderFS** and **NTSYNC**. Drop your own fragment at `~/.config/kernel_upgrade/config-fragment` to override it.

- **🧩 Kernel Configuration Editor:** Change kernel options in a clearly grouped editor (GUI page "Configuration") or in the terminal (`--edit-config`, `make menuconfig`). It starts from the distribution kernel's configuration, completed by `make olddefconfig` for the new kernel version, and marks options that are new in this version or were set by `olddefconfig`. Search, filters and the kernel's own help texts are included. Your changes are saved to the config fragment that every build merges in; `--check-config` (or "Check" in the GUI) shows which entries actually take effect.

<p align="center"><img src="assets/screenshot_config_en.png" width="720" alt="Kernel configuration editor"></p>

- **Secure Boot & DKMS Support:** Automated MOK (Machine Owner Key) generation, enrollment check, and signing of kernel images (`sbsign`). Keys are deployed as PEM and DER to `/var/lib/shim-signed/mok/`, so DKMS modules (e.g., DisplayLink `evdi`) get signed too.

- **🔄 Smart Version Validation:** Detects if the target kernel is already running or installed and offers alternatives. Packages that were already built are reused instead of recompiled.

- **🧹 Thorough Cleanup (`--purge-custom`, `--cleanup`):** Custom kernels are identified reliably by package origin, not by name. Removes packages, modules, headers, debug symbols, orphaned directories and old build leftovers. It also purges headers, tools and config remnants of distribution kernels that are no longer installed (update managers mark them as manually installed, so `apt autoremove` keeps them). This applies to every cleanup, is on by default and can be switched off with `--no-purge-orphans` or in the GUI. Installed distribution kernels are never touched.

- **🔁 Safety Reboot:** If a custom kernel is running, the system reboots once via `grub-reboot` into the distribution kernel, cleans up, and resumes the build automatically after login (in a terminal or in the GUI). Everything that needs the internet (version lookup, kernel download with checksum, dependencies) is done **before** the reboot, so the build continues right away even while Wi-Fi is still connecting. Aborting the countdown reverts everything. Use `--no-reboot` to skip the reboot.

- **💾 Disk Space Estimate:** Before anything is downloaded, the script (and the GUI) shows roughly how much space download & build, installation and `/boot` need and how much is free, adding up areas on the same drive. With too little space it stops and asks.

- **📁 Selectable Build Folder:** Build wherever there is room (`--build-dir` or in the GUI). A folder that is not empty is never emptied; the build then uses its own subfolder `kernel_upgrade_build`.

- **⚙️ Saved Settings:** The GUI keeps your choices (build folder, jobs, cleanup options, debug package …) in `~/.config/kernel_upgrade/kernel_upgrade.conf`. The script reads the same file, command line options take precedence.

- **Autosign Integration:** Installs a post-install hook that automatically signs future kernels.

- **Multilingual:** Script and GUI follow the system language: English, German, French, Spanish, Italian, Portuguese (Brazil), Polish, Russian, Chinese (Simplified) and Japanese. All texts are English and are translated through a shared gettext catalog; without a catalog everything stays English.

## 🛠 Prerequisites

- A Debian-based system (Ubuntu, Linux Mint, Debian, …) using GRUB
- Internet connection and root privileges (via `sudo`) – do **not** start the script itself with `sudo`
- About 45 GB of free disk space for the build
- For the GUI: GTK 4 and libadwaita ≥ 1.5 (Ubuntu 24.04, Linux Mint 22, Debian 13 or newer)

Build dependencies are installed automatically via `apt`.

## 📦 Installation & Usage

```bash
curl -fsSL https://raw.githubusercontent.com/SoulInfernoDE/compile-kernel-from-source/waydroid/kernel_upgrade | bash
```

That's it: script and GUI are installed to `~/.scripts`. Open a new terminal and run `kernel_upgrade`, or start **Kernel Upgrade** from your application menu.

## ⚙️ Parameters & Options

```
Build
--kernelversion VER     Force a version (e.g. 6.12.1) or a channel: stable | longterm | mainline
--jobs N                Number of parallel build jobs (default: all cores)
--build-dir DIR         Build folder (default: ~/Downloads/kernel_upgrade_build)
--mirror NAME           Download server: auto (default), kernel.org, tuna, ustc,
                        aliyun or a custom URL
--no-reboot             No safety reboot; build from the running custom kernel
--purge-custom          Deletes old custom kernels including leftovers
--purge-orphans         During cleanups, also remove orphaned packages of old
                        distribution kernels (default: on)
--no-purge-orphans      Do not remove orphaned packages
--with-dbg              Also install the (large) debug package
--keep-source           Keep the source tree after a successful build
--install-only          Only install existing finished packages, do not build
--ignore-space          Continue even if the space estimate says it is too little
-y, --yes               Answer all prompts with their default
--no-autosign           Do not install the autosign hook
--dry-run               Only show what would happen

Manage
--list                  Show installed kernels and available versions
--remove VER            Remove a single custom kernel
--cleanup               Only clean up, no build
--signonly [VER]        Only sign an existing kernel in /boot
--installautosign       Install/update the autosign hook
--uninstallautosign     Remove the autosign hook and optionally the keys
--install-system        Install script, GUI and icon
--update / --no-update  Update script and GUI now / skip the update check
--update-check          Only report whether an update exists (JSON)
--version, -h, --help   Show version or help

Kernel configuration
--edit-config           Edit kernel options in the terminal (make menuconfig);
                        changes are saved to the config fragment
--check-config          Show which entries of the config fragment take effect
--prepare-config        Only prepare sources and data for the GUI config editor
```

Environment variables: `KU_BUILD_DIR` (build directory), `KU_LOCALVERSION` (suffix, default `-waydroid`), `KU_NO_UPDATE=1`, `KU_NET_WAIT` (seconds to wait for the network, default 60).

**Settings file** `~/.config/kernel_upgrade/kernel_upgrade.conf` (written by the GUI, read by the script; command line options win):

```
BUILD_DIR=/mnt/data/kernel
JOBS=0              # 0 = all cores
WITH_DBG=false
KEEP_SOURCE=false
PURGE_CUSTOM=false
PURGE_ORPHANS=true
AUTOSIGN=true
SAFETY_REBOOT=true
MIRROR=auto        # auto | kernel.org | tuna | ustc | aliyun | https://…
```

## 🌐 Translations

All messages of script and GUI are English message IDs. Translations live in `po/<language>.po` and are compiled to `locale/<language>/LC_MESSAGES/kernel_upgrade.mo`; `--install-system` and the auto-updater copy the compiled catalogs to `~/.local/share/locale/`. The language is chosen by gettext as usual (`LANGUAGE`, `LC_ALL`, `LC_MESSAGES`, `LANG`).

After changing texts, refresh the catalog (needs the `gettext` package):

```bash
po/update-catalog.sh
```

Apart from German, the translations were created by machine translation and have not been reviewed by native speakers yet; corrections are welcome.

The script lists every message that is still untranslated. For a new language, copy `po/de.po` to `po/<language>.po`, translate it and add the language to `LANGS` in `po/update-catalog.sh` and to `CATALOG_LANGS` in `kernel_upgrade`.

## 🔐 Secure Boot Note

On the first run the script offers to generate new MOK keys and asks for a one-time password.

1. Reboot your system after the script finishes.
2. In the blue MOK Manager select: Enroll MOK → Continue → Yes → Enter Password → Reboot.

The new kernel can now be booted securely.

## 📂 File Structure

| Path | Purpose |
| --- | --- |
| `~/.scripts/` | Installation path of `kernel_upgrade` and `kernel_upgrade_gui` |
| `~/Downloads/kernel_upgrade_build/` | Default build folder: sources, build log and finished `.deb` packages |
| `~/.config/kernel_upgrade/kernel_upgrade.conf` | Saved settings of GUI and script |
| `~/.mok_keys/` | Your private UEFI keys (PEM and DER) |
| `/var/lib/shim-signed/mok/` | System path of the keys for `sbsign`, `dkms` and `kmodsign` |
| `/etc/kernel/postinst.d/sign_kernel_images` | Autosign hook |
| `~/.config/kernel_upgrade/config-fragment` | Custom config fragment (written by the config editor) |
| `<build folder>/config-editor/` | Data of the config editor: distribution config, base and merged config |
| `~/.local/share/locale/<language>/LC_MESSAGES/kernel_upgrade.mo` | Installed translation catalogs |
