#!/usr/bin/env bash
set -euo pipefail

if [[ "${DEBUG:-0}" == "1" ]]; then
	set -x
fi

set_login_key() {
	local value=$1
	shift
	local args=(--file /etc/plasmalogin.conf --group Greeter "$@")
	if [[ $(kreadconfig6 "${args[@]}") != "$value" ]]; then
		sudo kwriteconfig6 "${args[@]}" "$value"
	fi
}

main() {
	[[ /etc/systemd/system/display-manager.service -ef /usr/lib/systemd/system/plasmalogin.service ]] || return 0

	local source=files/wallpaper/.local/share/wallpapers/Kestrel-Map-Peel.png
	local image=/usr/local/share/wallpapers/Kestrel-Map-Peel.png
	local group=(--group Wallpaper --group org.kde.image --group General)
	if ! cmp -s "$source" "$image"; then
		sudo install -Dm644 "$source" "$image"
	fi
	set_login_key "file://$image" "${group[@]}" --key Image
	set_login_key "file://$image" "${group[@]}" --key PreviewImage
	set_login_key org.kde.image --key WallpaperPluginId
}

main "$@"
