# cachyos-update-steamos

Integrate CachyOS package updates with Steam's **Settings > System > Software
Updates** interface in a Gamescope session.

Steam already checks `/usr/bin/steamos-polkit-helpers/steamos-update` on
CachyOS. `gamescope-session-cachyos` currently redirects that call to a
`holo-update` stub which always reports that the system is current. This
package replaces only the recognized no-op stub with an updater backed by
CachyOS's normal package management tools.

## Behavior

- Steam's background check uses `checkupdates` for repository packages.
- If `paru` is installed, installed AUR and development packages are also
  checked with `paru -Qua --devel` using a consistent system updater state.
- Selecting **Apply** uses `paru -Syu` when `paru` is available.
- If `paru` is unavailable, Apply falls back to `pacman -Syu`.
- Repository and AUR updates are always performed as a complete system
  upgrade; partial upgrades are never attempted.
- Steam's updater protocol is preserved: status `0` means available/success,
  while status `7` means no update.

`paru` itself coordinates the transaction as root because Steam starts the
updater through its existing Polkit helper. AUR `PKGBUILD` evaluation and
package building are explicitly dropped to the locked `_cachyos-update`
system account by the included `paru-makepkg` wrapper. Build directories are
confined to `/var/cache/cachyos-update-steamos`, and root ownership is restored
before `paru` installs an artifact.

## Installation

```bash
git clone https://github.com/furbyhaxx/cachyos-update-steamos.git
cd cachyos-update-steamos
makepkg -si
```

After installation, open **Settings > System** in Steam Gaming Mode and select
**Check For Updates**. No Steam restart is required.

Prebuilt packages are also attached to tagged GitHub releases.

## Compatibility

This project currently targets CachyOS with `gamescope-session-cachyos`. The
installer verifies the SHA-256 hash of CachyOS's known no-op `holo-update`
implementation before enabling itself. It deliberately refuses to replace an
unknown implementation, preventing it from masking a future native CachyOS
updater.

An ALPM post-transaction hook restores the integration after upgrades to
`gamescope-session-cachyos`. Removing this package restores the most recently
displaced upstream stub.

Check integration status with:

```bash
readlink -f /usr/bin/holo-update
journalctl -t cachyos-update-steamos
```

## AUR Security

AUR packages are user-produced content. An unattended update cannot review a
changed `PKGBUILD`, and installed packages may contain privileged install
scripts. Enabling AUR updates therefore carries the same trust implications as
running `paru -Syu --noconfirm --skipreview` manually. Remove `paru` if you want
Steam to manage signed CachyOS/Arch repository packages only.

## Limitations

- CachyOS is rolling release, so only its existing stable OS channel is used.
- Steam shows one combined update operation rather than individual packages.
- Interactive package conflicts or PGP-key decisions fail the transaction and
  must be resolved from a terminal.
- The Steam Polkit policy supplied by CachyOS authorizes the update helper; this
  package does not install or broaden privilege policy.

## Development

```bash
bash tests/test-updater.sh
sudo bash tests/test-wrapper.sh
shellcheck holo-update paru-makepkg install-integration tests/*.sh
makepkg -f
```

## License

MIT
