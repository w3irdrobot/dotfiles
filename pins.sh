# shellcheck shell=bash
# shellcheck disable=SC2034 # Used by bootstrap.sh and scripts/vendor-pins.sh.
# Pinned vendor downloads. Bump with `dotfiles bump-pins`.
# Bitwarden: SHA256 from the GitHub release asset digest (RPM is unsigned).
# oss- is the open-source build; bit- is the commercial one.
readonly BITWARDEN_VERSION=2026.11.1
readonly BITWARDEN_URL=https://github.com/bitwarden/clients/releases/download/desktop-v$BITWARDEN_VERSION/oss-Bitwarden-$BITWARDEN_VERSION-x86_64.rpm
readonly BITWARDEN_SHA256=e51f5d54f1af0c1ffeef3ad1b85b9122fe7d3744a6a7d5c099aa36a7d52e49eb
# Discord: no vendor checksum or signature; SHA256 of the reviewed HTTPS download.
readonly DISCORD_VERSION=1.0.174
readonly DISCORD_URL=https://stable.dl2.discordapp.net/distro/app/stable/linux/x64/$DISCORD_VERSION/Discord.rpm
readonly DISCORD_SHA256=be43a2d54e2af9e80438501d2e019f52156fecbfaf440a6abe2f94777d1905c9
# Proton Mail: SHA512 from https://proton.me/download/mail/linux/version.json,
# signed RPM (https://proton.me/support/mail-desktop-verify-rpm-fedora).
readonly PROTON_MAIL_VERSION=1.16.1
readonly PROTON_MAIL_URL=https://proton.me/download/mail/linux/$PROTON_MAIL_VERSION/ProtonMail-desktop-beta.rpm
readonly PROTON_MAIL_SHA512=1d2ea724d71a12e9469620ce325e104be722c64394ad643d9e7d9fa81b9bdfb91b432f8e82ee499628a6f1d15ecff79e1ccdcaeb61db535b1265f02fa7943620
readonly PROTON_MAIL_FINGERPRINT=1c27df7a717bcbcac760a84c0db4b0701e5fb04a
# Signal: initial AppImage only; Signal updates itself afterwards.
readonly SIGNAL_VERSION=8.38.0
readonly SIGNAL_SHA256=e30880f87d7eeabf80b2a37e077ea334722a657777b6e30157233d467f6ab9cc
readonly SIGNAL_KEY_SHA256=f601d18a2a9fbdf2bd11379a90952dd8a3b8ab9776aeccabc539da63461f04f2
readonly SIGNAL_FINGERPRINT=4B16B7232DFAA439AD791002EF9F501F13EED94C
