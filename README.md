# Dotfiles

My Fedora KDE Plasma workstation. Fedora owns the system (RPMs, Flatpaks,
services); [Home Manager](https://github.com/nix-community/home-manager) owns my
user environment (CLI tools, fonts, shell, config files). Cloud and Kubernetes
tools stay off PATH until I ask for them.

## Install

On a fresh Fedora KDE (44+) install, as your normal user:

```bash
curl -fsSL https://dotfiles.w3ird.tech/install.sh | bash
```

That installs git, clones this repo to `~/projects/github.com/w3irdrobot/dotfiles`
over HTTPS (or fast-forwards an existing clone), and runs `bootstrap.sh`. If it
stops partway, fix the cause and run the same command again. Expect DNF and
Flatpak prompts. To review it
first, download `install.sh` and read it. To try a branch:
`... | bash -s -- --ref BRANCH`. Optional extras:

```bash
curl -fsSL https://dotfiles.w3ird.tech/install.sh | bash -s -- --docker --yubikey --bitcoin
```

Then log out and back in, run `sudo tailscale up --operator=$USER`, turn on Bitwarden's SSH agent,
move secrets over (`dotfiles secrets export` on the old machine, `dotfiles secrets import` here),
switch the checkout's remote to SSH, and set up
[agentfiles](https://github.com/w3irdrobot/agentfiles). The script prints the
exact commands.

## What goes where

| Thing | Where | How it's installed |
| --- | --- | --- |
| CLI tools, Nerd Fonts | `home.nix` | Home Manager, nixpkgs-unstable |
| Env vars, aliases, `~/.bashrc` | `home.nix`, `shell/` | Home Manager; Bash-only bits (prompt, functions) in `shell/` |
| Config files | `files/<tool>/` | Linked into `$HOME` by Home Manager, pointing at this checkout |
| kubectl, helm, k9s, kubie, opentofu, aws, gcloud, lazydocker | `flake.nix` | `cloud` devShell |
| Brave, Ghostty, VSCodium, Tailscale CLI and daemon | `repos/`, `bootstrap.sh` | Vendor RPM repos and COPRs |
| [Slipway](https://github.com/w3irdrobot/slipway) (Tailscale tray app) | `flake.nix`, `home.nix` | Home Manager starts `slipway --minimized` at graphical login via systemd |
| Bitwarden, Discord, Proton Mail, Signal | `pins.sh`, `scripts/vendor-pins.sh` | Pinned vendor downloads, checksum (and signature where published) verified |
| Telegram, Spotify, Gear Lever, Element | `bootstrap.sh` | User Flathub |
| System76 drivers and power | `bootstrap.sh` | COPR, only on System76 hardware |

`bootstrap.sh` also removes Fedora KDE defaults I don't use (KMail/Kontact/Akonadi,
games, niche KDE apps, Discover, Plasma Welcome, Firefox) and makes Ghostty the
Plasma terminal (Ctrl+Alt+T).

Config links point into the checkout, not the Nix store, so editing a file in
`files/` takes effect right away. Keep the checkout where it is.

## Everyday use

The `dotfiles` alias runs the `justfile` from anywhere:

```bash
dotfiles switch      # apply Home Manager, the Kestrel desktop and the lock-screen fade
dotfiles update      # pull, dnf, Flatpaks, pinned apps, bump flake.lock, switch, push the lock
dotfiles bump-pins   # move vendor app pins to their verified latest
dotfiles secrets export|import  # move keys and wallets between machines
dotfiles bootstrap   # rerun the Fedora setup (safe to repeat)
dotfiles check       # shellcheck, nixfmt, nix flake check
cloud                # shell with the cloud/k8s tools
```

Roll back a bad switch with `home-manager generations` and run the older
generation's `activate`.

If you use Kestrel’s lighter lock screen, [recheck the fade after Plasma updates](docs/designs/kestrel-plasma.md#lock-screen-fade-after-plasma-updates).

### Adding things

- **CLI tool:** add it to `home.packages` in `home.nix`, then `dotfiles switch`.
- **Config file:** put it under `files/<tool>/` in its home-relative path, add
  `<tool>` to `tools` in `home.nix` if it's new, then `dotfiles switch`.
- **GUI app or system service:** add it to `bootstrap.sh` (RPM, Flatpak, or a
  pinned download with checksum and signature checks).
- **Pinned app update:** `dotfiles update` reports newer Bitwarden, Discord,
  Proton Mail, and Signal releases. `dotfiles bump-pins` downloads them, checks the vendor
  checksums, and rewrites `pins.sh`; then `dotfiles update` and commit.

## Local settings and secrets

- Machine env overrides: `~/.config/bash/variables.sh` (template in
  [examples/local-variables.sh](examples/local-variables.sh)), mode `0600`.
- Git identity/signing: `~/.gitconfig_local`. SSH hosts: `~/.ssh/config.local`.
- Bitwarden holds SSH keys; Bash uses `~/.bitwarden-ssh-agent.sock` when
  `SSH_AUTH_SOCK` is unset.
- Moving keys between machines: [docs/secrets.md](docs/secrets.md).

## Other bits

- Home Manager starts Slipway at login, so Slipway disables its “Start Slipway at login” toggle.
- `tailscale-exit-node` lets you pick an online US Mullvad exit node or choose Random
  (needs a connected client with the Mullvad add-on).
- `home-routes CONNECTION...` routes the other home subnets through the LAN
  gateway even with an exit node on. NetworkManager keeps it; run once per
  connection (`nmcli connection show` lists them).
- Agent instructions, skills, and worker-node tooling live in
  [agentfiles](https://github.com/w3irdrobot/agentfiles), set up separately.
