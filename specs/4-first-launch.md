# Step 4: First launch

One window explains the two permissions. After that, Lipici is only an icon in the menu bar.

## Rules

| Rule | What happens |
|---|---|
| START-1 | The window opens on the first launch, and later whenever a permission is missing at launch. |
| START-2 | Each permission says what it is for, and has a button that leads to the right place. |
| START-3 | The window uses the name that the setting has on this version of macOS, and [in the language of this Mac](8-languages.md). |
| START-4 | When a permission is given, the window shows it within two seconds. If macOS offers to quit and reopen Lipici, the window comes back by itself. |
| START-5 | "Open Lipici when you log in" is on at first. It takes effect when you press Start. |
| START-6 | The menu bar icon has Pause or Resume, Clear History, Settings and Quit. While a permission is missing, it also has Finish Setup. |
| START-7 | The menu bar icon looks different while Lipici is paused. |
| START-8 | Lipici has no icon in the Dock. |
| START-9 | When a permission is taken away later, the window opens again. |

## The permissions

| What for | macOS 14 to 26 | macOS 27.0 to 27.2 | macOS 27.3 and later |
|---|---|---|---|
| Notice a held ⌘V, and paste | Accessibility | Device Control and Data Access | System & App Protection Override |
| Remember what you copy | not needed before 15.4 | Paste from Other Apps | Paste from Other Apps |

The texts in the window use the words of System Settings on macOS 27.3.1:

1. **System & App Protection Override:** click +, choose Lipici, and then "Override System Protections". macOS warns that the app can control the whole Mac, and asks for the password. The window can show Lipici in the Finder, in case it is missing from the menu of the + button.
2. **Paste from Other Apps:** the list is empty until an app has tried to read the clipboard once. So the button "Allow…" reads once and throws the result away. macOS then shows an alert, and Lipici appears in the list, where it gets a switch.

Why the permission has to be for every app: Lipici does not know in which app you will press ⌘V next.

## How it works

- `KeyboardAccess` and `ClipboardAccess` ask macOS for the current state. Nothing is remembered, because a permission can change at any time.
- On macOS 27.3, the answer for the keyboard can be yes although only single apps were chosen. So the window tries to start the event tap, and only that counts.
- `SystemSetting` knows the names, the instructions and the addresses of the two settings.
- `WelcomeModel` checks both permissions once per second while the window is open. After that, `AppController` checks them every three seconds.
- `LoginItem` wraps `SMAppService`.
- `SetupRecord` stores on disk that the setup was finished.

## Checked by

- `WelcomeModelTests`, `SettingNamesTests`, `MenuTests`, `AppStateTests`
- By hand: the whole window on a real Mac (START-4), a restart with "Open Lipici when you log in" (START-5), and no icon in the Dock (START-8)

Done when it works after a restart with no extra steps.
