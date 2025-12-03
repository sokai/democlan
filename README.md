# CLAN demo, powered by flake-parts

## Overview

* CLAN: <https://docs.clan.lol/>
* Powered by `flake-parts`:
    * <https://flake.parts/>
    * <https://docs.clan.lol/guides/flake-parts/>
* Sops: <https://github.com/getsops/sops>
    * Hint: you can use [`ssh-to-age`](https://github.com/Mic92/ssh-to-age) to generate a age key from an existing SSH key …
* Flake:
    * Based on [`flake-parts` CLAN template](https://git.clan.lol/clan/clan-core/src/commit/bf71b063f9d39e3c1e692dc3bb618714e59e6b5f/templates/clan/flake-parts)
    * Machines:
        * `demomachine`
    * Users:
        * `demouser`

## Preparation

1. Init: clone this repo
2. `nix flake show`
3. `nix flake check`
    * Should _fail_, because there are no `vars`/`secrets` ATM
4. `nix develop`
5. CLAN-CLI tests:
    * `clan show`
    * `clan machines list`: `demomachine`
    * `clan secrets list` (sub-commands: `clan secrets users list` + `clan secrets machines list`)
        * Should be empty
    * `clan vars list demomachine`
        * All vars are `<not set>`
6. `secret` for `demouser`:
    1. Sops (skip, if you already have a age key in `$XDG_CONFIG_HOME/sops/age/keys.txt`):
        1. `mkdir -p $XDG_CONFIG_HOME/sops/age/`
        2. `age-keygen -o $XDG_CONFIG_HOME/sops/age/keys.txt`
    2. `clan secrets users add demouser --age-key $XDG_CONFIG_HOME/sops/age/keys.txt`
7. `vars` for `demomachine`:
    1. Generate (passwords and secrets): `clan vars generate demomachine`
        * Generate or enter on every promt (as simple password, like `foo`)
    2. Details: `git log`
    3. Check passwords:
        * `demouser`: `clan vars get demomachine user-password-demouser/user-password`
        * `root`: `clan vars get demomachine user-password-demouser/user-password`
    4. Check `secret` for `demomachine`: `clan secrets list [demomachine]`

## User story: run/test `demomachine` in VM

1. Build VM: `nixos-rebuild build-vm --flake .#demomachine`
    * Same as `nix build .#nixosConfigurations.demomachine.config.system.build.vm`
2. Run VM
    * In Qemu window: `result/bin/run-demomachine-vm`
    * In current terminal: `QEMU_KERNEL_PARAMS=console=ttyS0 result/bin/run-demomachine-vm -nographic ; reset`
        * Hint: use `Ctrl-A x` to quit qemu
3. VM should boot w/o errors …

→ Problem: no login (`root` + `demouser`) possible :(

Hint: remove `./demomachine.qcow2` after config changes, before next VM run

Misc:

* [NixOS:nixos-rebuild build-vm](https://wiki.nixos.org/wiki/NixOS:nixos-rebuild_build-vm)
* Building w/ `build-vm-with-bootloader` has the same problem and running the VM in current terminal stops at GRUB, somehow …

## Questions

### `instances.admin`

* Why this results (as `var` per `machine`) in `root-password/password` (+ `root-password/password-hash`)?
    * How this relates to the [deprecation of the `clan.root-password` module]<https://docs.clan.lol/services/official/users/#migration-from-root-password-module>?

### `vars`

* `clan vars set demomachine VARID`: Why `multiple lines (press Ctrl-D […])`?
    * `clan vars generate demomachine` has single line …

### `secrets`

* Why `clan secrets list` only lists machine secrets and user secrets are _missing_?
