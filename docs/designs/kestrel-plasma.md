# Kestrel for KDE Plasma

Kestrel uses slate window surfaces, warm off-white text and dusty blue for focus.
Rust marks things that need attention. The desktop illustration shows a small
kestrel peeling up a corner of a map to reveal the sky. On the lock screen, the
bird has finished the job and is perched on the fold, leaving room in the center
for the clock and unlock field. [Original Kestrel palette and color roles](https://github.com/w3irdrobot/silentpaymentsdirectory/blob/master/docs/theme.md).

## Colors and wallpapers

Home Manager links the [KDE color scheme](../../files/plasma/.local/share/color-schemes/Kestrel.colors)
and both wallpapers from the dotfiles checkout. Run `dotfiles switch` to select
Kestrel and [Map Peel](../../files/wallpaper/.local/share/wallpapers/Kestrel-Map-Peel.png)
in the running Plasma session and [Perched](../../files/wallpaper/.local/share/wallpapers/Kestrel-Perched.png)
for the lock screen. The desktop picks up the same settings at Plasma login,
including when you switch from a text console before signing in.
Ghostty already has its own Kestrel theme.

Views use the same dark slate as the terminal. Slightly lighter headers, sidebars
and buttons separate controls from content. Selections pair a blue-gray fill
with cream text. Dusty blue outlines mark keyboard focus. The window decoration
and smoky blue-gray folder icons are separate design choices to check in Plasma.
[Window focus mockup](../../design-previews/kestrel/blue-window-focus.png) ·
[Lock screen mockup](../../design-previews/kestrel/lock-screen-clock.png).

In an isolated Fedora 45 session, Plasma loaded the scheme and Map Peel,
Dolphin drew the blue-gray folders and selection, and Ghostty loaded its
existing Kestrel palette. Perched also loaded in the Plasma lock-screen
tester. These captures show Fedora's stock panel and lock-screen clock.
[Desktop capture](../../design-previews/kestrel/fedora-desktop.png) ·
[Lock-screen capture](../../design-previews/kestrel/fedora-lock.png).

## Lock-screen fade after Plasma updates

**Recheck the unlock prompt whenever Fedora updates `plasma-desktop` or
`plasma-workspace`.** The first package owns the lock-screen layout and can
replace the local edit. The second owns Breeze’s wallpaper effect and can
change how it looks. The Kestrel patch sets the effect to 35% opacity while
the clock and password field are visible. Home Manager selects the wallpaper.
The fade is a separate, machine-wide edit.

1. Open a preview with `/usr/libexec/kscreenlocker_greet --testing` and move
   the mouse to show the password field. The perched bird should stay easy to
   see and the clock and password field should stay crisp. Close the preview.
2. If the heavy shade is back, run the following from the dotfiles checkout.
   This reapplies the one-line edit only if the installed QML still matches.

   ```bash
   fade_patch="$PWD/patches/kestrel-lock-fade.patch"
   lock_dir=/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen
   git -C "$lock_dir" apply --check "$fade_patch" &&
     sudo git -C "$lock_dir" apply "$fade_patch"
   ```

3. Reopen the preview and check the prompt again. If the patch check fails,
   inspect the `WallpaperFader` block in `$lock_dir/LockScreenUi.qml`. If it
   already sets `opacity: 0.35`, the edit survived. If Fedora changed the
   layout, leave the packaged file in place and review the patch against the
   new version. To undo an applied patch, run
   `sudo git -C "$lock_dir" apply -R "$fade_patch"`.

## Panel and launcher

Use one slim panel flush with the top of the primary display, a faint lower
edge and a couple of pixels of vertical breathing room. Put numbered workspaces
on the left and highlight only the current one. Omit window miniatures and
occupancy dots. Show running tasks from this workspace and let an app on
another workspace appear with a small rust mark when it requests attention.
Clicking it should take you straight to that window.

Keep the time centered with the short date immediately to its left on the same
line. Use compact type comparable to Dolphin's sidebar labels. Keep Bitwarden
visible on the right, put Element and Discord in the overflow, and show a
readable battery percentage even at full charge. Add a small bolt while
charging. An always-visible number is the first behavior to verify in the
panel slice. [Panel spacing and typography mockup](../../design-previews/kestrel/primary-display-tight-clock.png).

Super opens KRunner ready for typing. Exclude file matches. The agreed panel
drops the Kickoff button and pinned launchers shown in the earlier mockups.

## Switching windows and notifications

Use a thin dusty-blue outline for the focused window. Alt+Tab shows thumbnails
with small icons and window titles for the current workspace, including
minimized windows. Order them by recent use so one tap returns to the previous
window. Keep previews recognizable by wrapping onto a second row when needed.
[Alt+Tab mockup](../../design-previews/kestrel/alt-tab.png).

For now, every message notification an app sends gets a brief upper-right
banner below the panel, including the sender and a one-line preview. The panel,
switcher, notifications and lock-screen controls are follow-up implementation work.
