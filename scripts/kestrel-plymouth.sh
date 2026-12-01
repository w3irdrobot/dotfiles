#!/usr/bin/env bash
set -euo pipefail

if [[ "${DEBUG:-0}" == "1" ]]; then
	set -x
fi

prepare_theme() {
	local stage=$1
	local spinner=/usr/share/plymouth/themes/spinner
	cp -L "$spinner"/*.png "$stage/"
	rm -f "$stage/watermark.png"
	cp plymouth/background.png "$stage/"
	# Keep Fedora's prompt, keyboard indicators, animation and offline update screens.
	{
		printf '[Plymouth Theme]\nName=Kestrel\nDescription=Kestrel map peel\nModuleName=two-step\n\n'
		sed -n '/^\[two-step\]/,$p' "$spinner/spinner.plymouth" |
			sed -e 's|^ImageDir=.*|ImageDir=/usr/share/plymouth/themes/kestrel|' \
				-e '/^\[two-step\]$/a ScaleBackgroundImage=true'
	} >"$stage/kestrel.plymouth"
}

main() (
	local theme=/usr/share/plymouth/themes/kestrel
	local pending=/etc/plymouth/.kestrel-rebuild-pending
	local stage kernel
	stage=$(mktemp -d)
	trap 'rm -f -- "$stage"/*.png "$stage/kestrel.plymouth"; rmdir -- "$stage"' EXIT
	prepare_theme "$stage"
	if [[ ! -e $pending && $(plymouth-set-default-theme) == kestrel ]] && diff -qr "$stage" "$theme" >/dev/null; then
		return 0
	fi

	kernel=$(sudo grubby --default-kernel)
	if [[ $kernel != /boot/vmlinuz-* || ! -f $kernel ]]; then
		printf 'Could not identify the default Fedora kernel: %s\n' "$kernel" >&2
		return 1
	fi
	# An interrupted build must retry even if the files and theme selection match.
	sudo touch "$pending"
	sudo install -d -m755 "$theme"
	sudo rsync -rc --delete --chmod=D755,F644 "$stage/" "$theme/"
	sudo plymouth-set-default-theme kestrel
	printf 'Building the Kestrel boot image for %s.\n' "${kernel##*/}"
	sudo dracut --force --kver "${kernel#/boot/vmlinuz-}"
	sudo rm -f "$pending"
)

main "$@"
