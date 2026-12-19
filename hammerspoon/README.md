# Hammerspoon for macOS

These bindings follow the [Raycast shortcut list](../raycast/README.md). Use one
app to handle each shortcut. Clear overlapping hotkeys in Raycast before loading
Hammerspoon.

## Set up another Mac

Install Hammerspoon and link this folder from your dotfiles checkout. If you
already have a Hammerspoon config, review it before replacing it.

```sh
brew install --cask hammerspoon
ln -s "$HOME/.dotfiles/hammerspoon" "$HOME/.hammerspoon"
open -a Hammerspoon
```

Grant Hammerspoon access in System Settings under Privacy & Security →
Device Control and Data Access (Accessibility on older macOS versions).
Enable Launch Hammerspoon at login in its preferences. Quit and reopen
Hammerspoon if macOS still reports that access is missing.

## Shortcuts

- **Option + letter** opens or focuses the app in [apps.lua](apps.lua).
  Press it again while the app is in front to hide it.
- **Control + Option + H or L** cycles the left or right side through
  ½, ⅔ and ⅓. **J** places the window in the bottom half.
- **Control + Option + Y, O, N or .** selects the top left, top right,
  bottom left or bottom right quarter.
- **Control + Option + C** centers without resizing. **G** centers at
  two-thirds width with a little extra space above and below. **Return**
  maximizes within the margins.
- **Control + Option + = or -** grows or shrinks the window. Hold to repeat.
- **Control + Option + D** shows the desktop. Press it again to bring the
  windows back.

Adjust the outer margin and resize increment at the top of
[windows.lua](windows.lua). Adjacent tiles have no gap. Each app can enforce
its own minimum window size.

## Sync

Hammerspoon reloads after edits to `init.lua`, `apps.lua` or `windows.lua`.
Only sync these files with Macs you trust to run code. When using a Syncthing
allowlist, include the three files and their parent directory on each Mac.
Syncthing keeps ignore rules local to each device.
