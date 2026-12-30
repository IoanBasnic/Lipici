# Step 7: Other devices

What you copy on your iPhone, your iPad or another Mac is in the list too.

macOS has this built in and calls it Universal Clipboard. Your devices tell each other that something was copied. The text itself follows when somebody asks for it, and that can take a few seconds.

```text
  you copy on the iPhone ──▶ the Mac hears of it ──▶ the row is there: "On its way…"
                                                              │
                                     the text arrives ◀───────┘
                                            │
                                            ▼
                                 the same row shows the text
```

## Rules

| Rule | What happens |
|---|---|
| DEV-1 | A text from another device is saved like any other copy, with its formatting. |
| DEV-2 | Its row says "Another device", with an icon and a colour of its own. macOS does not tell which device or which app it was. |
| DEV-3 | The row is there as soon as the Mac knows about the copy. Until the text has arrived, it says "On its way…". |
| DEV-4 | Nothing waits for the other device. In the meantime the list opens, other items can be pasted, and new copies are saved. |
| DEV-5 | Picking a row that is still on its way sends ⌘V and leaves the clipboard alone. macOS then waits for the text, as it does without Lipici. |
| DEV-6 | The row leaves again when the text does not arrive within a minute, or when something else is on the clipboard before it does. |
| DEV-7 | The rows of an open list never move. A text that arrives is filled into its row. |
| DEV-8 | Only texts are fetched. Photos, videos and files stay on the other device until you paste them yourself. |
| DEV-9 | A switch in the settings turns this off. Copies from other devices are then neither read nor saved. It is on until you change it. |
| DEV-10 | The marks for private copies count here too, and so does Pause. |
| DEV-11 | It works in the other direction as well: what you pick in the list can be pasted on your other devices. |

## How it works

- macOS puts a mark on everything that was copied elsewhere, `com.apple.is-remote-clipboard`. `ClipboardRules` sees it in the list of types, without reading anything.
- `OtherDevice` fetches the text on a thread of its own. `NSPasteboard` crashes when two threads use it at the same time, which a stress test showed within seconds. The older Pasteboard Manager does not, because every reader has an object of its own there.
- When the text is here, `Clipboard` checks that the clipboard has not changed in the meantime. Only then the text belongs to the row.
- A picked text from another device is always written to the clipboard. From then on it stays on this Mac, also when the other device is gone.
- Lipici never writes anything back by itself. Two Macs with Lipici would otherwise send the same text back and forth.

### Text or file?

A copied file comes with its name as text. And according to people who use other clipboard apps, macOS can offer the address of a file next to a text with formatting. So the list of types decides:

| Text | Address of a file | Formatting | It is |
|---|---|---|---|
| yes | no | any | a text |
| yes | yes | yes | a text with formatting |
| yes | yes | no | a file with its name |
| no | any | any | a photo or something else |

### What a real copy looks like

On 30 December 2026, a small recorder looked at the kinds of the copies on a Mac with macOS 27.3.1, and never at their content. It saw a plain text from another device:

- The kinds were `public.utf8-plain-text`, `public.text` and the mark of macOS. There was no address of a file.
- Looking at the kinds took 8 ms. So macOS knows them before it fetches the text.
- The copy was still there 15 minutes later, with the same counter. So Lipici cannot tell when the other device has forgotten it. That is one more reason to fetch the text at once.

## Limits

- Lipici asks for the text as soon as it was copied, and not only when you paste. If it takes a while, macOS can show a small window with a progress bar.
- Both devices need the same Apple Account, Bluetooth, Wi-Fi and Handoff. An Android phone cannot do this with a Mac.
- A password from another device is saved if its app there did not mark it as private.

## Checked by

- `ClipboardRulesTests`, `OtherDeviceTests`, `HistoryTests`, `ListModelTests`, `PreferencesTests`. The tests play the other device, and decide when its text arrives.
- By hand, with a real iPhone: a text appears in the list (DEV-1), a photo does not (DEV-8), and a picked item can be pasted on the iPhone (DEV-11)

Done when a text that was copied on the iPhone can be picked on the Mac.
