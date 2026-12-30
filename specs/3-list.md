# Step 3: The list

The list shows your copies in colour, and pastes the one you pick.

```text
┌──────────────────────────────────────────────┐
│ ▌ 1  [icon]  Meeting moved to 3 pm, can...   │
│ ▌            Chat · just now       (Latest)  │
│ ▌ 2  [icon]  https://bakery.example/menu     │
│ ▌            Browser · 2 min ago             │
│ ▌ 3  [icon]  ■ #FF6B35                       │
│ ▌            Drawing · 5 min ago             │
└──────────────────────────────────────────────┘
```

## Rules for the list

| Rule | What happens |
|---|---|
| LIST-1 | The list opens next to the mouse pointer, on the screen with the pointer. It is always completely visible. |
| LIST-2 | The list does not take the focus. The current app stays active, with its text cursor. |
| LIST-3 | When the list opens, row 1 is selected. |
| LIST-4 | A row shows the app's icon, the text in one line, the app's name and the age of the copy. The first nine rows have a number. |
| LIST-5 | ↑ and ↓ move the selection. It stops at both ends, and the list scrolls along. |
| LIST-6 | Return and Enter paste the selected item. |
| LIST-7 | 1–9 paste that row at once. A number without a row does nothing. |
| LIST-8 | A click pastes that row. Moving the pointer over a row selects it. A pointer that rests does not change the selection. |
| LIST-9 | Esc, a click outside and a switch to another app close the list without pasting. |
| LIST-10 | To paste, the item goes onto the clipboard and moves to the top, and then ⌘V is sent to the current app. If row 1 is still on the clipboard, the clipboard is left alone. |
| LIST-11 | A text that is a web address shows its domain in bold. |
| LIST-12 | A text that is a colour code, such as `#FF6B35`, gets a swatch in that colour. Codes with 3, 4, 6 and 8 digits work. |
| LIST-13 | The age reads "just now", "2 min ago", "3 h ago", "yesterday" or "4 days ago", or the same in [another language](8-languages.md). |
| LIST-14 | An empty history shows one line that says so. |
| LIST-15 | The list is on screen less than 100 ms after the hold is detected. |
| LIST-16 | VoiceOver says the selected row when the list opens and when the selection moves. |
| LIST-17 | The newest copy has a chip that says "Latest". When you pick an older item, that item moves to row 1, and the chip stays with the newest copy. |

## Rules for colour

| Rule | What happens |
|---|---|
| COLOR-1 | The colour of an app is the main colour of its icon. |
| COLOR-2 | Black, white and grey icons have no main colour. Their apps get a colour from a fixed set, and it is always the same one. |
| COLOR-3 | Every row has a stripe and a light tint in the colour of its app. The selected row has a stronger tint and an outline. |
| COLOR-4 | The text stays black in light mode and white in dark mode. Its contrast is at least 7 to 1, and at least 4.5 to 1 on the selected row. The small second line has at least 4.5 to 1. |
| COLOR-5 | The colour is calculated once per app and then kept. |
| COLOR-6 | The chip has the colour of the app. Its text is black or white, whichever is easier to read, with a contrast of at least 4.5 to 1. |

## How it works

- `ListPanel` is a floating `NSPanel` that cannot become the key window. It shows over full-screen apps too.
- `ListModel` holds the rows and the selection. `ListView` and `RowView` draw them with SwiftUI.
- `ListController` opens and closes the panel. `LookAwayWatcher` notices clicks outside, other apps and other spaces.
- `PanelPlacement` calculates the position. It is a plain function of the pointer, the size and the screen.
- `IconColor` finds the main colour. It sorts the pixels of the icon by hue in the OKLab colour space, where equal steps look equal, and takes the strongest group.
- `RowColors` mixes the colour with the background. It lowers the amount until the text has enough contrast.

## Limits

- The list is for text. It has no pictures, no videos and no files.
- There is no search.

## Checked by

- `ListModelTests`, `PanelPlacementTests`, `RowColorsTests`, `IconColorTests`, `CopyKindTests`, `AgeTests`, `ListPanelTests`, `AppFlowTests`
- By hand, with the permission: picking with the keyboard, a number and the mouse in several apps (LIST-2, LIST-8, LIST-10), and a click outside (LIST-9)

Done when any item can be pasted without touching the mouse.
