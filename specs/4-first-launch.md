# Step 4: First launch

One window explains the two permissions. After that, Lipici is only an icon in the menu bar.

## Rules

| Rule | What happens |
|---|---|
| START-1 | The window opens on the first launch, and later whenever a permission is missing at launch. |
| START-2 | Each permission says in one sentence what it is for, and has one button that leads to the right place. |
| START-3 | The window uses the name that the setting has on this version of macOS. |
| START-4 | When a permission is given, the window shows it within two seconds. Lipici does not need a restart. |
| START-5 | "Open Lipici when you log in" is on at first. It takes effect when you press Start. |
| START-6 | The menu bar icon has Pause or Resume, Clear History and Quit. While a permission is missing, it also has Finish Setup. |
| START-7 | The menu bar icon looks different while Lipici is paused. |
| START-8 | Lipici has no icon in the Dock. |
| START-9 | When a permission is taken away later, the window opens again. |

## The permissions

| What for | macOS 14 to 26 | macOS 27.0 to 27.2 | macOS 27.3 and later |
|---|---|---|---|
| Notice a held ⌘V, and paste | Accessibility | Device Control and Data Access | System & App Protection Override |
| Remember what you copy | not needed before 15.4 | Paste from Other Apps | Paste from Other Apps |

On macOS 27.3, an app may be missing from the list of the first setting. Then you add it with the + button. The window says so and can show Lipici in the Finder.

## How it works

- `KeyboardAccess` and `ClipboardAccess` ask macOS for the current state. Nothing is remembered, because a permission can change at any time.
- `WelcomeModel` checks both once per second while the window is open.
- `LoginItem` wraps `SMAppService`.
- One value is stored on disk: that the setup was finished.

## Checked by

- `WelcomeModelTests`, `SettingNamesTests`, `MenuTests`
- By hand: the whole window on a real Mac, and a restart with "Open Lipici when you log in" (START-4, START-5, START-9)

Done when it works after a restart with no extra steps.
