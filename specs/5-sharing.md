# Step 5: Sharing

One command makes a disk image that other people can open.

## Rules

| Rule | What happens |
|---|---|
| SHARE-1 | `scripts/make-dmg.sh` builds the app and makes `build/Lipici.dmg`. It needs nothing but Xcode. |
| SHARE-2 | The disk image holds the app and a link to the Applications folder. |
| SHARE-3 | Without a Developer ID, the script still works. It says that macOS will warn people who open the app. |
| SHARE-4 | With a Developer ID, the script signs the app, has it checked by Apple, and attaches the result to the disk image. |
| SHARE-5 | Names, team numbers and passwords come from the environment or the keychain. They are never in the repository. |
| SHARE-6 | The app holds no paths from the Mac it was built on. The script stops if it finds one. |

## How it works

| Variable | Meaning |
|---|---|
| `SIGN_IDENTITY` | The name of a "Developer ID Application" certificate in your keychain |
| `NOTARY_PROFILE` | The name of a keychain profile made with `xcrun notarytool store-credentials` |

The app is built for Apple silicon and Intel. The disk image is put together in a temporary folder, because macOS adds hidden attributes to files on the Desktop and in iCloud Drive, and a signature does not allow them.

## Checked by

- By hand: running the script without a Developer ID (SHARE-1, SHARE-2, SHARE-3, SHARE-6), and a search for names and numbers in the repository (SHARE-5)
- Not checked yet: the signed way (SHARE-4). It needs a membership in the Apple Developer Program and a second Mac.

Done when another Mac can open it without a security warning.
