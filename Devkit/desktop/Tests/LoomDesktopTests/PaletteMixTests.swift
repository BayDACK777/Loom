@testable import LoomDesktop
import LoomCore
import XCTest

final class PaletteMixTests: XCTestCase {
    func testMixingWithClearRetainsTheOriginalRGB() throws {
        for name in ["Day", "Night"] {
            let palette = try Palette(file: nil, name: name)
            let accent = try XCTUnwrap(palette.ink(.token("accent")))
            for fraction in [0.25, 0.5, 0.75] {
                let ref = try XCTUnwrap(ColorRef(string: "accent+clear~\(fraction)"))
                let mixed = try XCTUnwrap(palette.ink(ref))
                XCTAssertEqual(mixed.r, accent.r, accuracy: 1e-12)
                XCTAssertEqual(mixed.g, accent.g, accuracy: 1e-12)
                XCTAssertEqual(mixed.b, accent.b, accuracy: 1e-12)
                XCTAssertEqual(mixed.a, 1 - fraction, accuracy: 1e-12)
            }
        }
    }

    func testMixWeightsChannelsByAlpha() throws {
        let palette = try Palette(file: nil, name: "Day")
        let ref = ColorRef.mix(.rgba(0xff0000ff), .rgba(0x0000ff00), 0.5)
        XCTAssertEqual(palette.ink(ref)?.packed, 0xff000080)
        let translucent = ColorRef.mix(.rgba(0xff000040), .rgba(0x0000ffc0), 0.5)
        XCTAssertEqual(palette.ink(translucent)?.packed, 0x4000bf80)
        let clear = ColorRef.mix(.rgba(0xff000000), .rgba(0x0000ff00), 0.5)
        XCTAssertEqual(palette.ink(clear), .clear)
    }

    func testOpaqueMixAndMixColorsKeepTheirExistingValues() throws {
        let palette = try Palette(file: nil, name: "Day")
        let red = ColorRef.rgba(0xff0000ff)
        let blue = ColorRef.rgba(0x0000ffff)
        XCTAssertEqual(palette.ink(.mix(red, blue, 0.5))?.packed, 0x800080ff)
        XCTAssertEqual(palette.ink(.mixColors(red, .rgba(0x0000ff00), 0.5))?.packed, 0x80008080)
    }
}
