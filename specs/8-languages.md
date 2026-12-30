# Step 8: Languages

You can copy in every language, and Lipici itself speaks six.

## Rules

| Rule | What happens |
|---|---|
| LANG-1 | A text is pasted exactly as it was copied, in every language and every script. That includes emoji, letters made of several parts, and characters that nobody sees. |
| LANG-2 | A row shows a text in its own direction. A text that runs from right to left is cut off at its end, and not at its beginning. |
| LANG-3 | Lipici speaks English, Romanian, German, French, Spanish and Italian. |
| LANG-4 | It takes the first language of the Mac that it speaks, and English when there is none. |
| LANG-5 | In the settings you can choose a language just for Lipici. The menu, the windows and the list change at once. |
| LANG-6 | Settings of macOS have the names that System Settings shows on this Mac. That is also true when the Mac speaks a language that Lipici does not. |
| LANG-7 | Every text of Lipici exists in all six languages. |
| LANG-8 | Numbers have the right plural: "acum 4 zile", but "acum 20 de zile". |
| LANG-9 | No text is cut off, in no language. |

## The words

- Things that belong to macOS have the names that Apple gives them, such as "Configurări sistem" or "Systemeinstellungen".
- Lipici speaks to people the way Apple does: formally in Romanian and French, and informally in German, Spanish and Italian.
- The names of the languages are written in the languages themselves, so everybody finds their own.
- In Romanian, "copii" are copies, but also children. So Lipici says "texte" there.

## How it works

- All texts are in `Localizable.xcstrings`, next to the code. The English text is the key.
- In the code, every text is written as `.lipici("Clear History")`. So nobody can forget in which file it belongs.
- `Language` knows the six languages. It finds the best one for the Mac, and looks up texts for places that are not a view, such as VoiceOver.
- `Preferences` holds the choice. Every window gets it as its `locale`, and SwiftUI then draws all texts again.
- `SystemWords` reads the names of settings from the file that System Settings itself uses. If a future macOS has no such file, the English name is shown.
- The app tells macOS which languages it speaks. So you can also choose one in System Settings, under Language & Region.

## Limits

- Texts that come from macOS, such as the menu of a text field, follow the language of the Mac.
- No native speaker has read the translations yet.

## Checked by

- `ScriptTests`, `LanguageTests`, `CatalogTests`, `SystemWordsTests`, `AgeTests`, `RowTextTests`, `PreferencesTests`
- `scripts/check-texts.sh` compares the texts in the code with the catalog. `scripts/test.sh` runs it after the tests (LANG-7)
- By hand: every window in every language, in light and dark (LANG-9), and a change of the language while the window is open (LANG-5)

Done when somebody can use Lipici without knowing a word of English.
