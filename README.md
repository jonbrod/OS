# OS – modulare NixOS-Konfiguration

Dieses Repo vereint die bisherigen Konfigurationen aus `ccc37`, `homeos` und `NixOS`
in einer modularen Flake.

## Struktur

```
modules/                 einzelne, über `options` einstellbare Module
  core/                  Basis: admin, git, yazi, Locale, Keymap, Tailscale, SSH, Nix, Netzwerk
  desktop/               Desktop aus homeos: Hyprland, Greeter/Sessions, Audio, Bluetooth, Docker, …
  gpu/                   GPU-/Treiberprofile und Treibermodule
  services/              Dienste: dashboard, grafana, homeassistant, mosquitto, telegraf,
                         victoriametrics, zigbee, nextcloud, syncthing, raid
  nixos/                 aus dem NixOS-Repo überführte, optionale Module:
                         apps, desktop (Plasma), development, gaming, remote,
                         pi-hole, searxng, minecraft, openwebui, backup, hermes, inference
  apps/                  EuroOffice
  users/                 Benutzer-Module: admin.nix, jonbrod.nix, ccc37.nix, ndrfragt.nix
legacy/nixos-repo/       unveränderte Host-Konfigs aus dem alten NixOS-Repo (Referenz;
                         Hermes-Fleet und alter Karl-Workstation-User sind nicht aktiv eingebunden)
roles/                   Rollen, die Module zusammen konfigurieren (selbst über `roles.<name>.*` einstellbar)
  core/                  Nix-Grundsystem; aktiviert Benutzer-Modul `admin`
  desktop/               Hyprland-Desktop inkl. Login-Sessions; aktiviert `jonbrod` (+ `ndrfragt`)
  smartGrow/             Dienste aus ccc37 (ohne Nextcloud); aktiviert Benutzer-Modul `ccc37`
  medienServer/          Nextcloud + EuroOffice + Syncthing-Spiegelung + optionales RAID
hosts/                   Geräte; aktivieren Rollen und können Modul-Optionen überschreiben
  laptop/                core + desktop (NVIDIA-Prime)
  pc/                    core + desktop (Intel)
  server/                core + smartGrow + medienServer (ersetzt den früheren Host ccc37)
  homeserver/            core + aus dem NixOS-Repo überführte Module (Pi-hole, Minecraft, Hermes/AI, Backup, Nvidia)
  minimal/               Live-/Installer-Stick auf Basis von roles.core
users/                   Home-Manager-Profile (jonbrod, NDRfragt, ccc37, shared)
assets/, shells/         Wallpaper und Shell-Dateien
modules/vm.nix           Overlay für die Test-VM-Varianten
```

## Rollen und Hosts

| Host   | Rollen                                  |
|--------|-----------------------------------------|
| laptop | `core`, `desktop` (Benutzer: `admin`, `jonbrod`, `NDRfragt`) |
| pc     | `core`, `desktop` (Benutzer: `admin`, `jonbrod`, `NDRfragt`) |
| server | `core`, `smartGrow`, `medienServer` (Benutzer: `admin`, `ccc37`) |
| homeserver | `core` + optionale NixOS-Module direkt (Benutzer: `admin`) |
| minimal | `core` (Live-Stick, SSH + Colmena) |

Jede Rolle ist über Optionen konfigurierbar, z. B.:

```nix
roles.core.locale = "de_DE.UTF-8";
roles.core.consoleKeyMap = "de-latin1";

roles.desktop.sessions = [
  { name = "Hyprland"; command = "start-hyprland"; comment = "Hyprland"; desktopNames = [ "Hyprland" ]; }
  { name = "TTY"; command = "/run/current-system/sw/bin/bash --login"; comment = "Textkonsole"; }
];

roles.smartGrow.grafana.port = 3000;
roles.smartGrow.nixos.searxng.enable = true;

roles.medienServer.mirror.devices = [
  { id = "SYNCTHING-DEVICE-ID"; name = "server2"; addresses = [ "dynamic" ]; }
];
roles.medienServer.raid = {
  enable = true;
  devices = [ "/dev/disk/by-id/..." "/dev/disk/by-id/..." ]; # 2 -> RAID1, ab 3 -> RAID5
  mountPoint = "/mnt/media";
};
```

Einzelne Module lassen sich zusätzlich direkt über ihre Optionen setzen, z. B.
`os.services.nextcloud.port = 8000;` oder `os.nixos.gaming.steam.enable = true;`.
Rollen setzen ihre Modulwerte mit `mkDefault`, damit Host-Overrides funktionieren.

## Bauen

```bash
nixos-rebuild switch --flake .#laptop
nixos-rebuild switch --flake .#pc
nixos-rebuild switch --flake .#server
nixos-rebuild switch --flake .#homeserver
nix build .#minimal-iso
```

## Bootbarer Minimal-Stick + Colmena

`hosts/minimal` nutzt `roles.core` (Admin-Benutzer mit SSH-Key, OpenSSH,
passwortloses sudo, NetworkManager, Tailscale, Git, Yazi, Locale/Keymap) und
baut ein bootbares ISO. Der Host ist zusätzlich als Colmena-Node `minimal`
eingebunden (`targetUser = "admin"`, `buildOnTarget = false`).

```bash
# ISO bauen
nix build .#minimal-iso

# Auf USB-Stick schreiben (Gerät anpassen!)
sudo dd if=result/iso/nixos-minimal.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

Nach dem Booten vom Stick:

```bash
# im Stick (Konsole oder per SSH von einem anderen Rechner):
ssh admin@<stick-ip>
# optional, damit Colmena den Stick per MagicDNS als "minimal" findet:
sudo tailscale up
```

Dann vom Rechner mit diesem Repo:

```bash
colmena apply --on minimal
```

Die Colmena-Zielnamen stehen in `flake.nix` unter `colmenaTargets`; falls der
Stick nicht per Tailscale/DNS erreichbar ist, dort `minimal = "<stick-ip>";`
setzen. Für ein anderes Ziel (z. B. `server`) entsprechend `colmenaTargets.server`
auf die IP/den Namen des gebooteten Sticks zeigen lassen.

## Jede Konfiguration als Test-VM

Es gibt keine eigenen VM-Hosts mehr. Jede reale Host-Konfiguration lässt sich direkt
mit `nixos-rebuild build-vm` testen; `modules/vm.nix` definiert dafür
`virtualisation.vmVariant` (GPU-Profil `vm`, Tailscale aus, 4 GB RAM, 2 Kerne):

```bash
nixos-rebuild build-vm --flake .#server
./result/bin/run-server-vm

nixos-rebuild build-vm --flake .#laptop
./result/bin/run-laptop-vm

nixos-rebuild build-vm --flake .#pc
./result/bin/run-pc-vm

nixos-rebuild build-vm --flake .#homeserver
./result/bin/run-homeserver-vm
```

Die physischen Host-Konfigurationen (`hardware-configuration.nix`, `boot.nix`)
bleiben unverändert; die VM-Variante überschreibt nur die nötigen Optionen.

Die VM-Disk-Images werden persistent außerhalb des Repos abgelegt, damit sie bei
neuen Builds nicht verloren gehen/überschrieben werden:

```
/home/jonbrod/vms/<host>.qcow2   z. B. /home/jonbrod/vms/server.qcow2
```

Konfigurierbar über `os.vm.diskDir` (Standard `/home/jonbrod/vms`) oder direkt
`os.vm.diskImage = "/pfad/zum/image.qcow2";`. Das Verzeichnis muss existieren
(`mkdir -p /home/jonbrod/vms`); `os.vm.diskImage = null` verwendet wieder ein
flüchtiges Image im tmpfs.

## Hinweise zu Secrets und Diensten

- Es wurden **keine Secrets** übernommen. agenix ist eingebunden, aber ohne
  `secrets/*.age`-Dateien. Tailscale startet ohne `authKeyFile`; der Auth-Key kann
  über `roles.core.tailscale.authKeyFile = "/pfad/zum/key";` gesetzt werden.
- Nextcloud (aktuelles Nixpkgs) legt keinen Adminbenutzer mehr per Option an.
  Nach dem ersten Start:
  ```bash
  nextcloud-occ user:add admin
  nextcloud-occ group:adduser admin admin
  ```
- Pi-hole läuft ohne `passwordFile` und generiert beim ersten Start ein Passwort
  (im Journal sichtbar). `roles.smartGrow.nixos.pi-hole.revServers` ist konfigurierbar.
- Backup (`services.homelab-backup`) nutzt einen Platzhalter als Passwortdatei.
- Die großen Hermes-/Inference-Module aus dem NixOS-Repo sind als optionale
  Module unter `modules/nixos/services/` vorhanden. Auf dem Host `homeserver`
  sind sie aktiviert; fehlende agenix-Dateien werden dort durch Platzhalter
  ersetzt (Agenten `joni`, `karl`, `nana`, `sabine`, Pi-hole, Minecraft,
  Hermes/AI-Stack und Backup).
- Syncthing spiegelt standardmäßig `/var/lib/nextcloud/data` über Tailscale.
  Für Produktion ggf. `roles.medienServer.mirror.folderPath` auf einen dedizierten
  Nextcloud-Ordner (z. B. Group Folder/External Storage) setzen.
- Das lokale RAID ist optional (`roles.medienServer.raid.enable`); `level = "auto"`
  wählt RAID1 bei 2 Geräten und RAID5 ab 3 Geräten.
