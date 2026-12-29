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

## Principles

These decide what to do when a spec leaves something open.

1. **Typing comes first.** Every key press on the Mac passes through Lipici. Nothing slow may run there.
2. **Copies stay in memory.** They are never written to a file, a log or the network.
3. **The list shows copies and nothing else.** No settings, no footer, no menu items.
4. **Colour is never the only clue.** The app's name and icon are always there.
5. **Say it when something is blocked.** Lipici never fails in silence because of a missing permission.
6. **No code from others.** Only what comes with macOS.

## Decisions

The first plan left some things open. This is what was decided, and why.

| Question | Decision | Why |
|---|---|---|
| Where is "at the cursor"? | At the mouse pointer | The position of the text cursor is not available in every app |
| How does the list get its keys? | From the same event tap that detects the hold. The list never gets the keyboard focus | Your app keeps its text cursor, its selection and its open menus |
| What is row 1? | The text that a tap on ⌘V pastes. A picked item moves to the top | One rule that is always true is easier to learn |
| Is formatting kept? | Yes, as rich text and HTML, up to 500 KB per item | Picking an item should give the same result as copying it again |
| What does any other key do while the list is open? | It closes the list and goes to your app | You can always just keep typing |
| Is a copy from an iPhone saved? | No | Reading it would start a transfer that you did not ask for |
| Is Pause remembered after a restart? | No | Neither is the history. The menu bar icon shows when Lipici is paused |
| How is the hold time set? | Fixed at 0.25 s | There is no settings window in the first version |

## Words

- **Tap**: ⌘V is pressed and released within 0.25 s.
- **Hold**: ⌘V stays down for 0.25 s.
- **Event tap**: the macOS feature that lets an app see key presses before other apps do, and hold them back.
- **Source app**: the app a copy came from.
- **Current app**: the app you are working in, which receives the paste.
