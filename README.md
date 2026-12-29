# Figure it out

## novastar: from a fresh Aurora install

`novastar` is an Apple Silicon Mac running [Aurora NixOS](https://github.com/aurora-silicon/nixos-aurora).
Install it from macOS with the [Aurora Installer](https://github.com/aurora-silicon/aurora-installer),
then run these steps on the installed system.

### 1. Finish the installer's first boot

Name the account `sheep` in the setup wizard, then log in with its password. On
an encrypted install, do this before switching: the first graphical sign-in is
what sets the disk password.

The config sets no password, so if you chose another account name, create
`sheep` now and log in as it:

```sh
sudo useradd -m -G wheel sheep
sudo passwd sheep
```

### 2. Back up the old config and clone

The Aurora setup is on the `novastar-aurora` branch; drop the `-b` option once
it is merged to `main`. Stay in this shell through step 5, since it provides git.

```sh
sudo cp -a /etc/nixos /etc/nixos.bak
export NIX_CONFIG="experimental-features = nix-command flakes"
nix shell nixpkgs#git
git clone -b novastar-aurora https://github.com/Sheepheerd/dotfiles ~/.dotfiles
cd ~/.dotfiles
```

### 3. Regenerate the hardware config

Do not skip this. The committed file has the previous install's disk UUIDs, and
a new install will not boot with them.

```sh
sudo nixos-generate-config --show-hardware-config > hosts/nixos/novastar/hardware-configuration.nix
```

If the fresh install's `system.stateVersion` differs from the one in
`hosts/nixos/novastar/default.nix`, set it to the fresh install's value.

The host config expects the installer's layout: GRUB, `/boot` on ext4 and the EFI
partition at `/boot/efi`. Check that the new file has `/`, `/home`, `/boot` and
`/boot/efi`, plus a `boot.initrd.luks.devices` entry if the disk is encrypted:

```sh
cat hosts/nixos/novastar/hardware-configuration.nix
```

### 4. Check the firmware

Aurora reads Wi-Fi and other peripheral firmware from the EFI partition at boot.

```sh
sudo ls -l /boot/efi/vendorfw/firmware.cpio
```

If the file is missing, stop and fix that first: Wi-Fi may not work after the
reboot.

### 5. Build and reboot

Use `boot` rather than `switch` the first time, because the kernel, bootloader
and desktop all change together. `accept-flake-config` enables Aurora's binary
cache; without it the kernel and Mesa are compiled locally.

```sh
sudo env "PATH=$PATH" "NIX_CONFIG=$NIX_CONFIG" \
  nixos-rebuild boot --flake ~/.dotfiles#novastar --option accept-flake-config true
sudo reboot
```

### 6. Verify and commit

```sh
uname -r
systemctl --failed
journalctl -u aurora-stage2-commit -u aurora-stage2-guard

cd ~/.dotfiles
git add hosts/nixos/novastar
git commit -m "chore: update novastar hardware config"
```

### Afterwards

- Rebuild: `update-n`
- Update Aurora: `sudo aurora-update`
- Roll back: pick an older generation in the boot menu, or run
  `sudo nixos-rebuild switch --rollback`
- SSH accepts keys only: the client needs the private key for `novastar.pub` or
  `deathstar.pub` in `secrets/keys/ssh`
