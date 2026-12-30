# How Lipici is specified

Lipici is built from specs. Each step has one, and it is written before the code.

- Every rule has a number, such as `KEY-3`.
- Every test carries the number of the rule it checks, so you can go from a rule to its proof and back.
- `scripts/spec-check.sh` lists the rules and the tests for each one. Rules that only a person or a real Mac can check are marked *by hand* in the spec.
- When the app should behave differently, the spec changes first, then the test, then the code.

## The steps

| Step | Spec | What it adds |
|---|---|---|
| 1 | [Hold to open](1-hold-to-open.md) | Tells a tap on ⌘V from a hold |
| 2 | [Capture](2-capture.md) | Remembers what you copy, and where it came from |
| 3 | [The list](3-list.md) | Shows the copies and pastes the one you pick |
| 4 | [First launch](4-first-launch.md) | Permissions, start at login, the menu bar icon |
| 5 | [Sharing](5-sharing.md) | One command that makes a disk image |
| 6 | [Settings](6-settings.md) | How the list opens, how many copies it has, and more |
| 7 | [Other devices](7-other-devices.md) | Texts from your iPhone, iPad and other Macs |
| 8 | [Languages](8-languages.md) | Lipici speaks six languages |

## Principles

These decide what to do when a spec leaves something open.

1. **Typing comes first.** Every key press on the Mac passes through Lipici. Nothing slow may run there.
2. **Copies stay in memory.** They are never written to a file, a log or the network. On disk there are only your settings, and a note that the setup was finished.
3. **The list shows copies and nothing else.** No settings, no footer, no menu items.
4. **Colour is never the only clue.** The app's name and icon are always there.
5. **Say it when something is blocked.** Lipici never fails in silence because of a missing permission.
6. **No code from others.** Only what comes with macOS.

## Decisions

Some questions have more than one good answer. This is what was decided, and why.

| Question | Decision | Why |
|---|---|---|
| Where is "at the cursor"? | At the mouse pointer | The position of the text cursor is not available in every app |
| How does the list get its keys? | From the same event tap that detects the hold. The list never gets the keyboard focus | Your app keeps its text cursor, its selection and its open menus |
| What is row 1? | The text that a tap on ⌘V pastes. A picked item moves to the top | One rule that is always true is easier to learn |
| Is formatting kept? | Yes, as rich text and HTML, up to 500 KB per item | Picking an item should give the same result as copying it again |
| What does any other key do while the list is open? | It closes the list and goes to your app | You can always just keep typing |
| What if you want the list first, without a hold? | There is a setting for it. ⌘V then opens the list, and a second ⌘V pastes | Pasting the newest copy stays quick: the same key twice |
| What marks the newest copy? | A chip, and not the first row | A picked item moves to row 1, so row 1 is not always the newest copy |
| Are pictures, videos and files saved? | No | Lipici is for text. ⌘V pastes everything else as always |
| Is a copy from an iPhone saved? | Yes, and a setting turns it off | You copy on the iPhone to use it somewhere. The price is that macOS fetches the text at once, and not only when you paste |
| What does the list show while a text is on its way? | Its row, without the text | You would look for it and think that it was lost |
| How does Lipici sound in other languages? | As Apple does in that language | Its windows talk about the settings of macOS, so both should use the same words |
| Is Pause remembered after a restart? | No | The history is not remembered either. The menu bar icon shows when Lipici is paused |
| Can the hold time be changed? | No, it is 0.25 s | It is longer than a tap and short enough to wait for. Who does not want to wait can open the list with a press |

## Checked by hand

What a test cannot prove was tried on a real Mac, with macOS 27.3.1 on Apple silicon, on 30 December 2026.

| Rules | Result |
|---|---|
| KEY-2, KEY-3, KEY-8, LIST-6, LIST-7 | A tap pastes and feels as before. A hold opens the list. The arrows, Return and the numbers paste |
| LIST-8, LIST-9 | The pointer selects, a click pastes, and a click outside closes the list |
| COPY-10, COLOR-1 | The rows show the right apps and fitting colours |
| START-2, START-3, START-4 | The setup window leads to both permissions, and they work without a restart |
| START-1 | A new version has to ask for the permissions again. Its setup window opened by itself, in the middle of the screen |
| START-5 | Lipici is in the login items. **Not tried yet:** a real restart |
| COPY-14 | On disk there is only the note that the setup was finished. There are no network connections |
| SHARE-1, SHARE-2, SHARE-3, SHARE-5, SHARE-6 | The script makes a disk image that installs and opens on the same Mac |
| LANG-9 | Every window and the list were drawn in all six languages, in light and dark. No text is cut off |

Measured with version 0.2, one hour after its start: 30 MB of memory, 35 MB at most, and 0.2 % of one processor core while idle.

**Not tried yet:**

- DEV-1 to DEV-11 with a real iPhone, iPad or second Mac. The tests play the other device, and once another program did. A recorder has seen the kinds of one real copy, but nobody has watched it in the list
- LIST-17, SET-3, SET-4 and SET-5: the chip, and the list with a press. The tests play through the whole flow, but nobody has watched it on a real Mac
- KEY-13 and START-9: taking a permission away while Lipici runs
- KEY-16: a hold after hours without use
- LIST-16: VoiceOver
- SHARE-4: signing and the check by Apple
- macOS 14 to 27.2, and Intel Macs. Lipici is built for them, but nobody has run it there
- Microsoft Word

## Words

- **Tap**: ⌘V is pressed and released within 0.25 s.
- **Hold**: ⌘V stays down for 0.25 s.
- **Event tap**: the macOS feature that lets an app see key presses before other apps do, and hold them back.
- **Source app**: the app a copy came from.
- **Current app**: the app you are working in, which receives the paste.
