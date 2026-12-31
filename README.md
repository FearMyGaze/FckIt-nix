# FckIt-nix

A flake-based NixOS configuration for an Intel laptop, with:

- **Limine** bootloader (UEFI)
- **Sway** configured declaratively through Home Manager
- **Waybar** as the Sway bar
- **Ghostty** terminal
- **Doom Emacs** configured through `nix-doom-emacs-unstraightened`
- **Rust**, **Go**, **Godot Mono** (+ .NET SDK)
- **Wine** (WoW64), Vulkan (Intel ANV / Mesa), DXVK
- **direnv** + nix-direnv, **Yazi**, **OpenCode**
- **Firefox** (default browser) and **Google Chrome**
- **Maple Mono NF** as the primary font
- **CLI tools**: `git`, `gh`, `eza`, `bat`, `zoxide`, `fzf`, `tldr`, `yt-dlp`, `lazygit`, `zellij`, `fastfetch`, `nix-output-monitor`, `grimshot`, **Python**
- **Apps / services**: **LibreOffice**, **Discord**, **Spotify (web)**, **ChatGPT** (desktop app), **ChatGPT (web)**, **LocalSend**, `swayimg`, **Tailscale**, `nixd` (Nix LSP)
- **Audio**: `pavucontrol` (GUI), `wiremix` and `alsamixer` (terminal)
- User **giwrgis**, home at `/home/giwrgis`, with `wheel` (sudo) access

Everything is pinned through `flake.lock` (created during installation), which
makes `nixos-unstable` behave reproducibly: a rebuild only changes when you
explicitly update the lock file.

## Install from scratch

This is the complete path from a blank T480s to a working system. Run these
commands from the **NixOS installer ISO booted in UEFI mode** (not legacy/CSM;
Limine needs an EFI System Partition). You need an internet connection and this
repository on a USB stick.

> **Warning:** the partitioning commands below erase the target disk. Check the
> device name with `lsblk` and back up anything you care about first.

> Already running NixOS? Skip steps 1–3, copy your existing
> `/etc/nixos/hardware-configuration.nix` into `hosts/laptop/`, create
> `flake.lock` with the command in step 5, then apply the configuration with
> `sudo nixos-rebuild switch --flake .#laptop` instead of `nixos-install`.

### 1. Connect to the network

```sh
nmtui          # pick a Wi-Fi network (or just plug in Ethernet)
```

### 2. Partition and format

Adjust `/dev/nvme0n1` if your disk has a different name. This creates a 1 GiB
ESP and uses the rest of the disk for an ext4 root:

```sh
lsblk                     # confirm the disk name first
parted /dev/nvme0n1 -- mklabel gpt
parted /dev/nvme0n1 -- mkpart ESP fat32 1MiB 1GiB
parted /dev/nvme0n1 -- set 1 esp on
parted /dev/nvme0n1 -- mkpart root ext4 1GiB 100%

mkfs.fat -F 32 -n BOOT /dev/nvme0n1p1
mkfs.ext4 -L nixos /dev/nvme0n1p2

mount /dev/disk/by-label/nixos /mnt
mount --mkdir /dev/disk/by-label/BOOT /mnt/boot
```

### 3. Copy this repository to the target disk

Copy it into the new user's home so it survives the reboot. Replace the source
path with wherever the repo is mounted on the ISO/USB:

```sh
sudo mkdir -p /mnt/home/giwrgis
sudo cp -r /path/to/FckIt-nix /mnt/home/giwrgis/FckIt-nix
sudo chown -R 1000:1000 /mnt/home/giwrgis/FckIt-nix
cd /mnt/home/giwrgis/FckIt-nix
```

(`giwrgis` is the first normal user, so it gets uid/gid 1000.)

### 4. Generate the hardware configuration

The checked-in `hosts/laptop/hardware-configuration.nix` is only a placeholder
so the flake evaluates. **Replace it with the real generated file**; the
placeholder will not boot a real machine.

```sh
sudo nixos-generate-config --root /mnt
sudo cp /mnt/etc/nixos/hardware-configuration.nix \
  hosts/laptop/hardware-configuration.nix
```

### 5. Create `flake.lock` and install

The installer ISO does not enable flakes by default, so pass the flag for the
lock step. `nixos-install` enables flakes internally.

```sh
nix --extra-experimental-features 'nix-command flakes' flake lock

# the lock file (and the copied hardware config) are created as root
sudo chown -R 1000:1000 /mnt/home/giwrgis/FckIt-nix

sudo nixos-install --flake .#laptop
```

`nixos-install` asks for a root password at the end and then installs the
system. The first build may take a while because Emacs is built from the
overlay.

### 6. First boot

Reboot, remove the ISO, and log in at the `tuigreet` screen:

- **user:** `giwrgis`
- **password:** `changeme`

Change the password immediately:

```sh
passwd
```

### 7. Finish the setup

```sh
cd ~/FckIt-nix
sudo nixos-rebuild switch --flake .#laptop

# optional but recommended
sudo tailscale up
sudo fwupdmgr refresh && sudo fwupdmgr update
```

Then edit the Git identity in `home/giwrgis/app-config.nix`
(`programs.git.settings.user`) and rebuild. Hibernation, the power-profile
switch, and the other tuning are already applied by the modules.

## Layout

```
flake.nix                         inputs and host wiring
hosts/laptop/default.nix          machine identity + module imports
hosts/laptop/hardware-configuration.nix   replace with your generated file on install

modules/nixos/default.nix         imports every system module
modules/nixos/boot.nix            Limine, base kernel params, /tmp cleanup
modules/nixos/system.nix          everything else: locale, hardware support,
                                  audio, fonts, users, packages, Nix,
                                  networking, desktop, kernel tuning, storage

modules/nixos/hardware/           Intel GPU and power management

home/giwrgis/default.nix          Home Manager entry point + session vars
home/giwrgis/packages.nix         every user package
home/giwrgis/desktop-entries.nix  every .desktop entry
home/giwrgis/app-config.nix       small program settings
home/giwrgis/theming.nix          Gruvbox palettes, GTK/Qt, theme-toggle
home/giwrgis/doom-emacs.nix       Doom Emacs
home/giwrgis/dev.nix              Zed env, direnv, uv, OpenCode
home/giwrgis/sway.nix             Sway config + keybindings
home/giwrgis/swaywardlock.nix     SwayWardLock config
home/giwrgis/LogoSoft.nix         LOGO! launcher + MIME types
home/giwrgis/waybar.nix           Waybar config + CSS
home/giwrgis/doom.d/              Doom Emacs configuration
```

## Daily use

```sh
# apply changes
sudo nixos-rebuild switch --flake .#laptop

# update all inputs (nixpkgs, Home Manager, Doom Emacs), then rebuild
nix flake update
sudo nixos-rebuild switch --flake .#laptop

# undo the last switch
sudo nixos-rebuild switch --rollback
```

Home Manager is integrated into the NixOS configuration, so `nixos-rebuild`
handles both. There is no separate `home-manager switch`.

Because Sway is installed system-wide and Home Manager only writes its config
(`package = null`), an already running Sway session is not reloaded
automatically after a rebuild. Press `Super+Shift+r` to reload the config.

## Doom Emacs

Doom Emacs is configured in `home/giwrgis/doom-emacs.nix`, with its Doom
configuration in `home/giwrgis/doom.d/`. The module installs Emacs through
`nix-doom-emacs-unstraightened`.

By default it uses `pkgs.emacs`. To choose a different Emacs package, set
`programs.doom-emacs.emacs` in `home/giwrgis/doom-emacs.nix`, then rebuild.

## Sway

`Super` is the modifier key (`Mod4`).

| Keys                        | Action                          |
| --------------------------- | ------------------------------- |
| `Super+Return`              | Terminal (Ghostty)              |
| `Super+d`                   | Application launcher (fuzzel)   |
| `Super+Shift+q`             | Close window                    |
| `Super+Shift+r`             | Reload Sway                     |
| `Super+f`                   | Toggle fullscreen               |
| `Super+Shift+space`         | Toggle floating                 |
| `Super+1..0`                | Switch workspace                |
| `Super+Shift+1..0`          | Move window to workspace        |
| `Super+h/j/k/l`             | Focus window                    |
| `Super+Shift+h/j/k/l`       | Move window                     |
| `Super+r`                   | Resize mode (then arrows, Esc)  |
| `Print`                     | Screenshot region to clipboard  |
| Volume / brightness keys    | Handled by `wpctl`/`brightnessctl` |

Configuration lives in:

- `home/giwrgis/sway.nix` — keybindings, input, colors, startup
- `home/giwrgis/waybar.nix` — bar modules and styling

### Changing the keyboard layout

In `home/giwrgis/sway.nix`, the `type:keyboard` input has
`xkb_layout = "us";`. For a Greek/US setup use:

```nix
xkb_layout = "us,gr";
xkb_options = "grp:alt_shift_toggle";
```

## Theming

Everything is Gruvbox: **Gruvbox Dark** and **Gruvbox Light** GTK themes,
matching `Gruvbox-Plus-Dark`/`Gruvbox-Plus-Light` icons, and Gruvbox palettes
for Waybar, fuzzel, Sway borders/background and Ghostty. The palettes live in
`home/giwrgis/theming.nix`.

Both variants are installed. The moon/sun button on the right side of Waybar
runs `theme-toggle`, which switches GTK/Qt apps, icons, Waybar, fuzzel and Sway
immediately — no rebuild needed. The choice is stored in
`$XDG_STATE_HOME/theme-mode` and survives reboots.

`theme-toggle light` and `theme-toggle dark` also work from a terminal.

Ghostty uses `light:Gruvbox Light,dark:Gruvbox Dark` and follows the desktop
colour scheme. Changing the theme names or editing the palettes in
`theming.nix` still requires a rebuild; switching between the two does not.

## Common customizations

| What                | Where                                             |
| ------------------- | ------------------------------------------------- |
| Hostname            | `hosts/laptop/default.nix`                        |
| Timezone / locale   | `modules/nixos/system.nix`                        |
| Sway keybindings    | `home/giwrgis/sway.nix`                           |
| Waybar layout/theme | `home/giwrgis/waybar.nix`                         |
| App theme (light/dark) | `home/giwrgis/theming.nix`                     |
| Printing (CUPS/Avahi)  | `modules/nixos/system.nix`                     |
| Doom Emacs          | `home/giwrgis/doom-emacs.nix` + `doom.d/`         |
| Terminal (Ghostty)  | `home/giwrgis/app-config.nix`                     |
| Default browser     | `home/giwrgis/app-config.nix` (`xdg.mimeApps`)    |
| Primary font        | `modules/nixos/system.nix` + per-app fonts        |
| Spotify / web apps  | `home/giwrgis/desktop-entries.nix`                |
| User groups/password| `modules/nixos/system.nix`                        |
| Packages            | `home/giwrgis/packages.nix` or `modules/nixos/system.nix` |

## Performance tuning (T480s)

`modules/nixos/system.nix` and the related hardware modules are
tuned for the ThinkPad T480s (Intel 8th-gen CPU with UHD 620 graphics, 16 GiB
RAM, 256 GB NVMe SSD).

Across the configuration this adds:

- kernel parameters: `nowatchdog`, `preempt=full`, Intel GPU FBC/PSR/fastboot,
  and NVMe APST disabled
- zram tuning (zstd, 50% of RAM, high priority) plus zram-friendly `vm.*`
  sysctls
- BBR TCP congestion control, `fq` qdisc, TCP Fast Open, larger inotify limits
- `systemd-oomd` on user slices, `irqbalance`, Wi-Fi power saving off
- automatic power profile switching: **performance** on AC, **balanced** on
  battery (udev reacts to plug/unplug)
- `snd_hda_intel power_save=0` to avoid audio pops/crackle
- boot no longer waits for NetworkManager to come online
- Nix builds limited to `max-jobs = 2` / `cores = 4` (16 GiB RAM), plus the
  `nix-community.cachix.org` binary cache
- Limine keeps 5 generations instead of 10 (saves ESP space)
- `noatime` on `/`, journald capped at 500 MB, NixOS manual disabled
- monitoring/benchmark tools: `sensors`, `nvtop`, `intel_gpu_top`, `powertop`,
  `s-tui`, `stress-ng`, `fio`, `smartctl`, `nvme`, `iotop`, `iostat`, `ncdu`,
  `duf`

A few settings are deliberate trade-offs:

- `mitigations=off` disables CPU vulnerability mitigations for speed. Delete it
  from `system.nix` if you want them back.
- `nvme_core.default_ps_max_latency_us=0` disables NVMe power saving to avoid
  latency spikes; it uses more idle power.
- If the internal display flickers, remove `i915.enable_psr=1` from
  `system.nix`; some T480s panels dislike panel self-refresh.

Useful commands:

```sh
sensors
nvtop
intel_gpu_top
sudo powertop
iostat -xz 1
sudo nvme smart-log /dev/nvme0
sudo smartctl -a /dev/nvme0
ncdu /
duf
powerprofilesctl status          # profile is switched automatically
```

`services.throttled` is left commented out; enable it only if the CPU stays at
low clocks under load.

## Hibernation

`modules/nixos/system.nix` adds an **8 GiB swapfile** at `/swapfile` and makes
`systemctl hibernate` work:

```sh
systemctl hibernate
```

Because the machine boots via UEFI and nixos-unstable uses systemd in the
initrd, systemd stores the swapfile location in the `HibernateLocation` EFI
variable before hibernating and resumes from it automatically on the next boot.
No manual `resume_offset=` kernel parameter is needed.

The hibernation image must fit in the swapfile. With 16 GiB of RAM, an 8 GiB
swapfile only works while roughly 8 GiB or less is in use. If
`systemctl hibernate` reports “Not enough swap space for hibernation”, change
`size = 8192;` to `size = 16384;` in `system.nix` and rebuild.

## Notes

- `hardware.graphics` installs Mesa, which provides the Intel **ANV** Vulkan
  driver. `vulkan-loader`, `vulkan-tools`, `intel-media-driver` and 32-bit
  Vulkan support are enabled for Wine/games.
- Wine is `wineWow64Packages.stable`; `winetricks` and `dxvk` are installed.
- Tailscale is enabled, but you must authenticate once with
  `sudo tailscale up`.
- `fwupd` is enabled. On AC power, run `sudo fwupdmgr refresh` and
  `sudo fwupdmgr update` once to install BIOS/Thunderbolt/SSD firmware fixes,
  then reboot.
- Audio can be managed from a terminal with `wiremix` (PipeWire mixer),
  `alsamixer` (hardware/ALSA), and `wpctl` (WirePlumber status/defaults).
  `pavucontrol` is still available as the GUI mixer.
- Discord runs through `NIXOS_OZONE_WL=1`, so it uses Wayland/Ozone.
- Spotify is a Chrome app window (`google-chrome --app=https://open.spotify.com`)
  exposed through `xdg.desktopEntries`, so it appears in fuzzel as
  “Spotify (Web)”. No native Spotify client is installed.
- The official **ChatGPT** desktop app is installed through the nixpkgs
  `chatgpt` package (it needs `nixpkgs.config.allowUnfree`, already enabled in
  `flake.nix`). The Chrome app window at `https://chatgpt.com` remains
  available separately in fuzzel as “ChatGPT (Web)”.
- LOGO! Soft Comfort runs through Bottles (`Logo-Soft-Comfort` bottle) via
  `logo-soft-comfort`. Fuzzel shows a single visible launcher that starts the
  app with no file argument; `.lld`/`.lsc` files are opened through a hidden
  MIME-handler entry (`logo-soft-comfort-project.desktop`). Bottles-generated
  duplicate desktop shortcuts for the same bottle/program are removed during
  activation so Fuzzel does not show a second entry.
- The login shell is Zsh. Every interactive shell prints a red, bold
  `Be carefull` followed by `This machine has no brain use your own`.
- LocalSend is enabled with `programs.localsend`, which opens TCP/UDP 53317 in
  the firewall. Use it to send files to phones/other computers on the LAN.
- `nix-output-monitor` provides `nom`; use e.g. `sudo nom build .#nixosConfigurations.laptop.config.system.build.toplevel` for prettier build output.
- The default user password is intentionally `changeme`. Change it with
  `passwd` after the first login.
- If an update breaks evaluation, `sudo nixos-rebuild switch --rollback`
  returns to the previous generation, and `git checkout flake.lock` restores
  the previous input set.
- `nixos-unstable` is used but pinned by `flake.lock`. For a more conservative
  setup, switch the two URLs in `flake.nix` to `nixos-26.05` and
  `home-manager/release-26.05` (commented there), then run `nix flake update`.
