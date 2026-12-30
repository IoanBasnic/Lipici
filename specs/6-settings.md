# Step 6: Settings

You decide how the list opens, how many copies it has, whether copies from your other devices are in it, and which language Lipici speaks.

## Rules

| Rule | What happens |
|---|---|
| SET-1 | Settings has its own window. It opens from the menu bar icon. The list itself still shows copies and nothing else. |
| SET-2 | "Open the list" has two choices: "When you hold ⌘V" and "When you press ⌘V". The first one is on until you change it. |
| SET-3 | With "press", the list opens as soon as ⌘V goes down. Nobody has to hold anything. |
| SET-4 | With "press", another ⌘V pastes the selected item. So ⌘V twice pastes row 1. This works even when the second ⌘V comes before the list is on the screen. |
| SET-5 | With "press", ⌘V still pastes directly when the clipboard holds something that is not in the list: a picture, a file, a private copy, or anything copied during a pause. Holding ⌘V then opens the list. |
| SET-6 | With "press", a ⌘V that another app sends is pasted directly too. It was not you who pressed it. |
| SET-7 | The list has 5 to 50 copies, and 20 until you change it. Any other number becomes the nearest possible one. |
| SET-8 | When you make the list shorter, the oldest copies leave at once. |
| SET-9 | A change works at once. It is still there after a restart of Lipici or the Mac. |
| SET-10 | With "press", the list also opens when the clipboard is empty, because there is nothing to paste. Some password managers empty it after a while. |

## Why ⌘V must not always open the list

The list holds texts. If ⌘V always opened it, nobody could paste a picture, a file or a password from a password manager any more. So with "press", the list only opens when the newest thing on the clipboard is also row 1 of the list.

```text
                     ┌─ it is row 1 ───────▶ the list opens at once
  ⌘V goes down ──────┤
                     └─ it is not listed ──▶ a tap pastes, a hold opens the list
```

## How it works

- `Preferences` holds both values and stores them on disk.
- `SettingsView` shows them. The two ways to open the list look like rows of the list, and the chosen one is selected.
- `KeyRules` knows two facts from the main thread: how the list opens, and whether the newest copy is in the list. So the decision is made at once, on the keyboard thread.
- The second fact can be 0.3 s old, because the clipboard is looked at four times per second. So `AppController` looks again right before the list opens at once. If something new is there that Lipici does not save, it pastes instead of opening the list.
- macOS tells for every key press which app sent it. Real keys have no sender.

## Checked by

- `PreferencesTests`, `KeyRulesTests`, `HistoryTests`, `ClipboardTests`, `AppFlowTests`, `MenuTests`, `SmallWindowTests`
- By hand: both ways to open the list in several apps, and a picture with "press" (SET-3, SET-4, SET-5)
