import Foundation

extension LocalizedStringResource {
    /// A text of Lipici. All of them are in `Localizable.xcstrings`, with the English text as the key.
    static func lipici(_ text: String.LocalizationValue) -> LocalizedStringResource {
        LocalizedStringResource(text, bundle: #bundle)
    }
}
