/// How ⌘V opens the list (SET-2).
enum ListOpening: String, Sendable {
    /// A tap pastes, and a hold opens the list.
    case hold
    /// The list comes first, and another ⌘V pastes.
    case press
}
