/// The colours of one row, made from the colour of its app (COLOR-3, COLOR-4).
struct RowColors: Equatable {
    let background: RGB
    let stripe: RGB
    let text: RGB
    let secondText: RGB
    /// The text on the chip, which has the colour of the stripe (COLOR-6).
    let chipText: RGB

    /// The colour of the list behind the rows.
    static func canvas(isDark: Bool) -> RGB {
        isDark ? RGB(0.115, 0.115, 0.125) : .white
    }

    init(app: RGB, isSelected: Bool, isDark: Bool) {
        // Very light and very dark colours would vanish, so they move towards the middle.
        var shade = OKLab(app)
        shade.lightness = isDark ? min(max(shade.lightness, 0.58), 0.85) : min(max(shade.lightness, 0.42), 0.74)
        stripe = shade.rgb
        text = isDark ? .white : .black

        let strength = switch (isSelected, isDark) {
        case (false, false): 0.13
        case (true, false): 0.42
        case (false, true): 0.20
        case (true, true): 0.52
        }
        background = Self.mix(
            stripe, into: Self.canvas(isDark: isDark), strength: strength, text: text, contrast: isSelected ? 4.5 : 7
        )
        secondText = Self.softer(text, on: background)
        chipText = stripe.contrast(with: .white) >= stripe.contrast(with: .black) ? .white : .black
    }

    /// Lowers the strength until the text has enough contrast.
    private static func mix(_ color: RGB, into canvas: RGB, strength: Double, text: RGB, contrast: Double) -> RGB {
        var strength = strength
        var mixed = color.over(canvas, opacity: strength)
        while text.contrast(with: mixed) < contrast, strength > 0 {
            strength -= 0.02
            mixed = color.over(canvas, opacity: strength)
        }
        return mixed
    }

    /// Makes the second line as soft as its contrast allows.
    private static func softer(_ text: RGB, on background: RGB) -> RGB {
        var opacity = 0.62
        var softer = text.over(background, opacity: opacity)
        while softer.contrast(with: background) < 4.6, opacity < 1 {
            opacity = min(opacity + 0.02, 1)
            softer = text.over(background, opacity: opacity)
        }
        return softer
    }
}
