#!/usr/bin/env bash
set -euo pipefail

if [[ "${DEBUG:-0}" == "1" ]]; then
	set -x
fi

main() {
	local lock_dir=/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen
	local patch_file="$PWD/patches/kestrel-lock-fade.patch"

	if git -C "$lock_dir" apply --reverse --check "$patch_file" 2>/dev/null; then
		return 0
	fi
	if ! git -C "$lock_dir" apply --check "$patch_file"; then
		printf 'Kestrel fade skipped. Review the patch against the installed Plasma lock screen.\n' >&2
		return 1
	fi

	printf 'Applying the 35%% Kestrel fade to the system lock screen.\n'
	sudo git -C "$lock_dir" apply "$patch_file"
}

main "$@"
