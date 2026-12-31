# shellcheck shell=bash
# shellcheck disable=SC2034 # Used by bootstrap.sh and scripts/vendor-pins.sh.
# Pinned vendor downloads. Bump with `dotfiles bump-pins`.
# Bitwarden: SHA256 from the GitHub release asset digest (RPM is unsigned).
# oss- is the open-source build; bit- is the commercial one.
readonly BITWARDEN_VERSION=2026.11.2
readonly BITWARDEN_URL=https://github.com/bitwarden/clients/releases/download/desktop-v$BITWARDEN_VERSION/oss-Bitwarden-$BITWARDEN_VERSION-x86_64.rpm
readonly BITWARDEN_SHA256=45276d4bc2b31983965e9918f8e2f124bb873f5c1a335455393bfef62d803a35
# Discord: no vendor checksum or signature; SHA256 of the reviewed HTTPS download.
readonly DISCORD_VERSION=1.0.177
readonly DISCORD_URL=https://stable.dl2.discordapp.net/distro/app/stable/linux/x64/$DISCORD_VERSION/Discord.rpm
readonly DISCORD_SHA256=0d0108c1aaf2fc343b72a446d45f938b37faa83b05fcaedf80a4cd3ec4c2cadc
# Proton Mail: SHA512 from https://proton.me/download/mail/linux/version.json,
# signed RPM (https://proton.me/support/mail-desktop-verify-rpm-fedora).
readonly PROTON_MAIL_VERSION=1.17.0
readonly PROTON_MAIL_URL=https://proton.me/download/mail/linux/$PROTON_MAIL_VERSION/ProtonMail-desktop-beta.rpm
readonly PROTON_MAIL_SHA512=5342f25391e2ee42e31027d2e1bc0148a8cb158a0ddd4e1c62499f1a0099d15b214a0518d45939f869f3517a3d64958bbb9946c63b3850e0949b3e8c601fe551
readonly PROTON_MAIL_FINGERPRINT=1c27df7a717bcbcac760a84c0db4b0701e5fb04a
# Signal: initial AppImage only; Signal updates itself afterwards.
readonly SIGNAL_VERSION=8.39.3
readonly SIGNAL_SHA256=175bf1ab519e3904ccd7c9b7fa41ddc0e5e0047d9880e3ecc0bdcbb585b1fa93
readonly SIGNAL_KEY_SHA256=f601d18a2a9fbdf2bd11379a90952dd8a3b8ab9776aeccabc539da63461f04f2
readonly SIGNAL_FINGERPRINT=4B16B7232DFAA439AD791002EF9F501F13EED94C
