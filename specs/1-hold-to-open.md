# Step 1: Hold to open

A tap on ⌘V pastes, as it always did. Holding ⌘V opens the list. This is how Lipici works until you choose "When you press ⌘V" in the [settings](6-settings.md).

## The problem

When ⌘V goes down, nobody knows yet whether it will be a tap or a hold. If the key press went to the current app at once, a hold would always paste first. So Lipici keeps the key press back for a moment, and sends it on as soon as the answer is clear.

For a tap, that moment ends when you release the key. It lasts as long as your finger is down.

## Rules

| Rule | What happens |
|---|---|
| KEY-1 | When ⌘V goes down, the key press is kept back until it is clear whether it is a tap or a hold. |
| KEY-2 | When V or ⌘ is released within 0.25 s, the kept key press is sent on first, and then the release. The app gets the same events in the same order as without Lipici. |
| KEY-3 | When ⌘V is still down after 0.25 s, the list opens. The app gets nothing. |
| KEY-4 | While V stays down, the repeated key presses that macOS creates never reach the app. |
| KEY-5 | When another key or a mouse button goes down before the answer is clear, the paste is sent first. Nothing arrives out of order. |
| KEY-6 | ⌘V together with ⇧, ⌥ or ⌃ is not touched, so "Paste and Match Style" works as before. |
| KEY-7 | V, C and X are found by the letter the key types, so other keyboard layouts work. On layouts without Latin letters, the position of the key decides. |
| KEY-8 | While the list is open, ↑, ↓, Return, Enter, 1–9 and Esc go to the list and not to the app, with or without ⌘. This includes their release. |
| KEY-9 | Any other key closes the list and goes to the app. ⌘V counts as another key too, except with the setting "When you press ⌘V" (SET-4). |
| KEY-10 | Modifier keys always reach the app. |
| KEY-11 | The keyboard has its own thread. A busy window or a slow clipboard cannot delay typing. |
| KEY-12 | When macOS switches the event tap off, Lipici switches it on again, and a kept ⌘V is sent on. It also looks by itself every five seconds, because macOS does not always say so. |
| KEY-13 | When the permission is taken away, the event tap is removed, so that the keyboard keeps working. |
| KEY-14 | Lipici ignores key presses that it sent itself. |
| KEY-15 | The letter of a key is only looked at while ⌘ is down. |
| KEY-16 | Lipici asks macOS not to slow it down in the background. The hold time would become longer, and copies could be missed. |

## How it works

```text
           ⌘V down                 0.25 s passed
  idle ───────────────▶ waiting ───────────────────▶ list open
   ▲                       │                             │
   │   released, or any    │                             │
   │   other key or click  │     picked, Esc, click      │
   └───────────────────────┴──── outside, other key ─────┘
```

- `KeyRules` holds this picture as plain Swift. It knows no macOS types, so every rule can be tested without a permission.
- `TapLoop` turns macOS events into `KeyEvent` values, asks `KeyRules`, and does what it says.
- `KeyTap` starts and stops the thread, and passes commands such as "open the list" to the main thread in the right order.
- `Keyboard` is what the rest of the app sees of all this. The tests have their own one, so they never type anything on your Mac.

A key whose press was hidden from the app stays hidden until it is released. Without this, an app would see a key go up that never went down, or get a paste for every repeat after you picked an item with the mouse.

## Limits

- Holding ⌘V no longer pastes again and again. Tap it several times instead.
- In password fields, macOS hides the keyboard from all other apps. ⌘V pastes there as usual, and a hold does not open the list.

## Checked by

- `KeyRulesTests`, `TapLoopTests`, `KeyboardLayoutTests`
- By hand, with the permission: a tap and a hold in several apps (KEY-2, KEY-3, KEY-8), taking the permission away while Lipici runs (KEY-13), and a hold after Lipici was idle for a long time (KEY-16)

Done when a tap feels normal and a hold works every time.
