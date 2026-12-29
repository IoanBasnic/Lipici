import Testing
@testable import LipiciKit

@Suite("Row colours")
struct RowColorsTests {
    /// Colours from all around the wheel, from very dark to very light, and the greys.
    private static let samples: [RGB] = stride(from: 0.0, through: 1, by: 0.125).flatMap { red in
        stride(from: 0.0, through: 1, by: 0.125).flatMap { green in
            stride(from: 0.0, through: 1, by: 0.125).map { RGB(red, green, $0) }
        }
    }

    @Test("COLOR-4: the text has a contrast of at least 7 on a row and 4.5 on the selected row", arguments: [false, true])
    func textContrast(isDark: Bool) {
        for sample in Self.samples {
            let row = RowColors(app: sample, isSelected: false, isDark: isDark)
            let selected = RowColors(app: sample, isSelected: true, isDark: isDark)
            #expect(row.text.contrast(with: row.background) >= 7, "\(sample)")
            #expect(selected.text.contrast(with: selected.background) >= 4.5, "\(sample)")
        }
    }

    @Test("COLOR-4: the second line has a contrast of at least 4.5 on every row", arguments: [false, true])
    func secondLineContrast(isDark: Bool) {
        for sample in Self.samples {
            for isSelected in [false, true] {
                let row = RowColors(app: sample, isSelected: isSelected, isDark: isDark)
                #expect(row.secondText.contrast(with: row.background) >= 4.5, "\(sample)")
            }
        }
    }

    @Test("COLOR-4: the text is black in light mode and white in dark mode")
    func textColor() {
        for sample in Self.samples {
            #expect(RowColors(app: sample, isSelected: true, isDark: false).text == .black)
            #expect(RowColors(app: sample, isSelected: true, isDark: true).text == .white)
        }
    }

    @Test("COLOR-3: the selected row is stronger than the others", arguments: [false, true])
    func selectionIsStronger(isDark: Bool) {
        let canvas = RowColors.canvas(isDark: isDark)
        for sample in Self.samples where OKLab(sample).chroma > 0.05 {
            let row = RowColors(app: sample, isSelected: false, isDark: isDark).background
            let selected = RowColors(app: sample, isSelected: true, isDark: isDark).background
            #expect(OKLab(selected).distance(to: OKLab(canvas)) > 1.5 * OKLab(row).distance(to: OKLab(canvas)), "\(sample)")
        }
    }

    @Test("COLOR-6: the text on the chip has a contrast of at least 4.5", arguments: [false, true])
    func chipContrast(isDark: Bool) {
        for sample in Self.samples {
            let row = RowColors(app: sample, isSelected: false, isDark: isDark)
            #expect(row.chipText == .black || row.chipText == .white)
            #expect(row.chipText.contrast(with: row.stripe) >= 4.5, "\(sample)")
        }
    }

    @Test("OKLab goes back and forth without a loss")
    func labRoundTrip() {
        for sample in Self.samples {
            let back = OKLab(sample).rgb
            #expect(abs(back.red - sample.red) < 0.001 && abs(back.green - sample.green) < 0.001 && abs(back.blue - sample.blue) < 0.001)
        }
    }

    @Test("The contrast follows the WCAG formula")
    func contrastFormula() {
        #expect(RGB.black.contrast(with: .white) == 21)
        #expect(abs(RGB(0.5, 0.5, 0.5).contrast(with: .white) - 3.98) < 0.01)
    }
}
