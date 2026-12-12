# Kestrel for KDE Plasma

Kestrel uses slate window surfaces, warm off-white text and dusty blue for selections and focus.
Burnt orange marks things that need attention. At sign-in, a little kestrel
pulls back the map to reveal the sky. On the desktop he sits on the fold,
looking pleased with himself. [Original Kestrel palette and color roles](https://github.com/w3irdrobot/silentpaymentsdirectory/blob/master/docs/theme.md).

## Colors and wallpapers

Home Manager links the [KDE color scheme](../../files/plasma/.local/share/color-schemes/Kestrel.colors)
and both wallpapers from the dotfiles checkout. Run `dotfiles switch` to select
Kestrel and [Perched](../../files/wallpaper/.local/share/wallpapers/Kestrel-Perched.png)
on the desktop and [Map Peel](../../files/wallpaper/.local/share/wallpapers/Kestrel-Map-Peel.png)
on the lock screen. When Plasma Login is the active display manager, the same
command copies Map Peel to `/usr/local/share/wallpapers/` so the greeter can
read it before sign-in. It sets the wallpaper keys in `/etc/plasmalogin.conf`.
The first switch needs sudo for this machine-wide setting.

At disk unlock, the bird glides toward the loose corner. Fedora's Plymouth
passphrase field sits above center. [Fedora disk-unlock capture](../../design-previews/kestrel/fedora-disk-unlock.png).
`dotfiles switch` installs the Kestrel theme using Fedora's Spinner controls
and rebuilds the default boot kernel's initramfs with sudo. Future kernel
installs pick up the selected theme. Subsequent switches skip the rebuild
when the theme and artwork match. Reboot to see the opening scene.

Views use the same dark slate as the terminal. Slightly lighter headers, sidebars
and buttons separate controls from content. Selections pair a blue-gray fill
with cream text. Dusty blue outlines mark keyboard focus. Folders use smoky blue-gray icons.
[Window focus mockup](../../design-previews/kestrel/blue-window-focus.png) ·
[Early lock screen mockup](../../design-previews/kestrel/lock-screen-clock.png).

In the original Fedora 45 preview, Plasma loaded the scheme and Map Peel,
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
After Home Manager finishes, `dotfiles switch` checks the installed layout.
If the fade is already set, the check finishes without sudo. If the stock
layout matches the patch, the script uses sudo to apply the machine-wide edit.
`dotfiles update` runs the same switch after upgrading Fedora. If the layout
has changed and neither check matches, the command reports the mismatch and
stops. Review the patch against Fedora’s new `WallpaperFader` block.

After an update, preview the result with `/usr/libexec/kscreenlocker_greet
--testing` and move the mouse to show the password field. The pulling bird
should stay easy to see and the clock and password field should stay crisp.
To undo the edit until the next switch, run this from the dotfiles checkout:

```bash
sudo git -C /usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen \
  apply -R "$PWD/patches/kestrel-lock-fade.patch"
```

## Panel and launcher

Run `dotfiles switch` to apply the panel to every connected display. Plasma
also applies it at login. If you plug in another display later, rerun
`dotfiles switch` to configure it. The layout reuses an existing top panel or
taskbar on each screen. It removes Kickoff and Peek at Desktop.

Use the same 38 px panel on both displays, flush with the top edge. The
lighter slate surface and a one-pixel blue-gray rule separate it from a
maximized window’s title bar. Task buttons have 3 px of breathing room above
and below their painted backgrounds. [Fedora comparison, before above and
after below](../../design-previews/kestrel/panel-padding-comparison.png).

The blue tile on the left marks the current workspace. Switching desktops shows
the workspace numbers for one second. Switching again restarts the timer.
Omit window miniatures and occupancy dots. Show running tasks from
this workspace and let an app on another workspace appear with a small rust
mark when it requests attention.
Clicking it should take you straight to that window.

Center the clock. Use muted gold (`#E5BF8D`) for the time and the regular
panel text color for the short date immediately to its left. The Kestrel clock
uses KDE's Digital Clock from the pinned Plasma source so the date and time
share one calendar button. Use compact type comparable to Dolphin's sidebar
labels. The tray sorts Main Battery with the hardware entries, just before
Networks in the English layout. Show the percentage even at full charge,
with a small bolt while charging. Keep Bitwarden visible, put Element and
Discord in the overflow, and leave the
hidden-icons chevron at the far right.

Click the clock to see the kestrel inspecting Wednesday in the calendar’s Days
view. [Fedora calendar preview](../../design-previews/kestrel/fedora-calendar.png).

Dolphin defaults to Details view with Name, Size, and Modified. Folders with
their own saved view keep it when per-folder settings are enabled.

The Kestrel pointer is plain ivory with a dark edge and defaults to 24 px. When an app asks for
a wait or progress cursor, three rust-colored tail feathers flick and settle.
Text, links, and resize handles use Breeze. [Cursor preview](../../design-previews/kestrel/cursor-tail-flick.gif).

Super opens KRunner in Plasma's floating position, horizontally centered about
a third of the way down the active screen. A user service override scales the
launcher to 125%. Commands launched with KRunner's “Run in Terminal Window”
action can inherit that scale. File matches are disabled.
[Fedora launcher and tray preview](../../design-previews/kestrel/fedora-krunner.png).

Super+Esc locks the session. To open System Monitor, press Super and type its name.

## Volume and screen brightness

The volume and screen-brightness keys show a slim dusty-blue bar and a small
percentage near the bottom center. A gold sun marks brightness. Muting shows
“Audio Muted,” and amplified volume keeps Plasma’s warning colors.
[Fedora volume and brightness popups](../../design-previews/kestrel/fedora-levels.png).

On Fedora 45, Plasma Shell loads the popup from `org.kde.plasma.workspace.osd`.
`dotfiles switch` installs a user service override that adds Kestrel’s version
to the shell’s QML import path and restarts the running shell when it changes.

## Switching windows and notifications

Tap Alt+Tab to return to the previous window. Hold Alt and press Tab to browse
the current workspace in order of recent use, including minimized windows.
Each preview has a small app icon and a window title. The app name appears
when it adds information. A dusty-blue outline marks the selection and the
grid wraps when a row fills. `dotfiles switch` selects Kestrel Thumbnails in
KWin. [Fedora Alt+Tab preview](../../design-previews/kestrel/fedora-alt-tab.png).

Message banners appear at the upper right below the panel. Plasma shows the
sender or channel supplied by the app and up to three lines of the message. The
default timeout is four seconds. Hover to pause it. Messages saved in notification
history keep their full text. Chat and mail categories and the desktop’s usual
messaging apps get the short preview. Critical alerts use Plasma’s normal layout.
[Fedora message banner](../../design-previews/kestrel/fedora-message-banner.png).

A one-pixel dusty-blue outline (`#8AA8C5`) follows the focused floating or tiled window.
Maximized and fullscreen apps have a plain edge. Bring a smaller window in
front and the outline follows it, including over a fullscreen app.
`dotfiles switch` enables the Kestrel Window Focus effect in KWin.
When the effect first loads, it treats a window already filling the whole
work area as maximized until KWin reports a resize or maximize change.
[KCalc over fullscreen Dolphin on Fedora](../../design-previews/kestrel/fedora-window-focus.png).
