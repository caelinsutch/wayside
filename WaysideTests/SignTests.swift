import XCTest
@testable import Wayside

final class RouteBulletTests: XCTestCase {
    func testKeepsDigitsAndUppercaseLetters() {
        XCTAssertEqual(RouteBullet.sanitize("7"), "7")
        XCTAssertEqual(RouteBullet.sanitize("NQ"), "NQ")
        XCTAssertEqual(RouteBullet.sanitize("v9"), "V9")
    }

    func testLimitsToTwoCharacters() {
        XCTAssertEqual(RouteBullet.sanitize("ABC"), "AB")
        XCTAssertEqual(RouteBullet.sanitize("1234"), "12")
    }

    func testDropsEverythingElse() {
        XCTAssertEqual(RouteBullet.sanitize(" a-b "), "AB")
        XCTAssertEqual(RouteBullet.sanitize("é!"), "")
        XCTAssertEqual(RouteBullet.sanitize("🚇7"), "7")
        XCTAssertEqual(RouteBullet.sanitize("٣"), "", "Only ASCII digits are allowed")
        XCTAssertEqual(RouteBullet.sanitize(""), "")
    }

    func testInitAndDecodingSanitize() throws {
        XCTAssertEqual(RouteBullet(text: "xyz", color: .black).text, "XY")
        let json = #"{"text":"a b c","color":{"red":2,"green":-1,"blue":0.5}}"#
        let bullet = try JSONDecoder().decode(RouteBullet.self, from: Data(json.utf8))
        XCTAssertEqual(bullet.text, "AB")
        XCTAssertEqual(bullet.color, RGBColor(red: 1, green: 0, blue: 0.5))
    }
}

final class SignTests: XCTestCase {
    func testDefaultSignIsValid() {
        let sign = Sign()
        XCTAssertEqual(sign.bullets.count, 3)
        XCTAssertEqual(sign.pointer, .arrow)
        XCTAssertEqual(sign.timeFormat, .system)
        XCTAssertEqual(sign.leftBackground, .black)
        XCTAssertEqual(sign.rightBackground, .black)
    }

    func testTextKeepsUpToThreeLines() {
        XCTAssertEqual(Sign.sanitizeText("One"), "One")
        XCTAssertEqual(Sign.sanitizeText("One\nTwo\nThree"), "One\nTwo\nThree")
    }

    func testFourthLineJoinsTheThird() {
        XCTAssertEqual(Sign.sanitizeText("One\nTwo\nThree\nFour"), "One\nTwo\nThree Four")
        XCTAssertEqual(Sign.sanitizeText("One\nTwo\nThree\n"), "One\nTwo\nThree")
        XCTAssertEqual(Sign.sanitizeText("A\r\nB\rC\nD"), "A\nB\nC D")
    }

    func testTrailingReturnIsKeptWhileTyping() {
        XCTAssertEqual(Sign.sanitizeText("One\n"), "One\n")
    }

    func testTextLengthIsCapped() {
        let long = String(repeating: "a", count: 200)
        XCTAssertEqual(Sign.sanitizeText(long).count, Sign.maxTextLength)
    }

    func testAlwaysExactlyThreeBullets() {
        let one = RouteBullet(text: "1", color: Palette.red)
        XCTAssertEqual(Sign(bullets: []).bullets.count, 3)
        XCTAssertEqual(Sign(bullets: [one]).bullets.count, 3)
        XCTAssertEqual(Sign(bullets: [one]).bullets[0], one)
        XCTAssertEqual(Sign(bullets: [one]).bullets[1].text, "")
        XCTAssertEqual(Sign(bullets: Array(repeating: one, count: 5)).bullets.count, 3)
    }

    func testBulletEditsAreSanitizedAndBoundsChecked() {
        var sign = Sign()
        sign.setBulletText("nqr", at: 2)
        XCTAssertEqual(sign.bullets[2].text, "NQ")
        sign.setBulletColor(Palette.green, at: 0)
        XCTAssertEqual(sign.bullets[0].color, Palette.green)
        let before = sign
        sign.setBulletText("X", at: 3)
        sign.setBulletColor(Palette.red, at: -1)
        XCTAssertEqual(sign, before)
    }

    func testBackgroundPerWidget() {
        var sign = Sign()
        sign.setBackground(Palette.blue, for: .left)
        sign.setBackground(Palette.orange, for: .right)
        XCTAssertEqual(sign.background(for: .left), Palette.blue)
        XCTAssertEqual(sign.background(for: .right), Palette.orange)
    }

    func testTitle() {
        XCTAssertEqual(Sign(text: "Downtown\n& Uptown").title, "Downtown & Uptown")
        XCTAssertEqual(Sign(text: "").title, "Untitled sign")
    }

    func testCodableRoundTrip() throws {
        let sign = Sign(
            text: "Platform\n9",
            bullets: [
                RouteBullet(text: "V7", color: .black),
                RouteBullet(text: "V8", color: .white),
                RouteBullet(text: "V9", color: Palette.yellow),
            ],
            direction: .downLeft,
            pointer: .icon,
            iconName: "sos",
            timeFormat: .twentyFourHour,
            leftBackground: Palette.green,
            rightBackground: Palette.purple
        )
        let decoded = try JSONDecoder().decode(Sign.self, from: JSONEncoder().encode(sign))
        XCTAssertEqual(decoded, sign)
    }

    func testDecodingRepairsInvalidStoredSign() throws {
        let json = """
        {"id":"\(UUID().uuidString)","text":"a\\nb\\nc\\nd",
         "bullets":[{"text":"toolong","color":{"red":1,"green":0,"blue":0}}]}
        """
        let sign = try JSONDecoder().decode(Sign.self, from: Data(json.utf8))
        XCTAssertEqual(sign.text, "a\nb\nc d")
        XCTAssertEqual(sign.bullets.count, 3)
        XCTAssertEqual(sign.bullets[0].text, "TO")
        XCTAssertEqual(sign.direction, .upRight)
        XCTAssertEqual(sign.iconName, Sign.defaultIcon)
    }

    func testEightDirectionsAt45DegreeSteps() {
        XCTAssertEqual(ArrowDirection.allCases.count, 8)
        XCTAssertEqual(ArrowDirection.allCases.map(\.degrees), [0, 45, 90, 135, 180, 225, 270, 315])
        XCTAssertEqual(ArrowDirection.allCases.filter(\.isDiagonal), [.upRight, .downRight, .downLeft, .upLeft])
    }
}

final class RGBColorTests: XCTestCase {
    func testHex() {
        XCTAssertEqual(RGBColor(hex: 0xFF0080), RGBColor(red: 1, green: 0, blue: 128.0 / 255))
    }

    func testClampsChannels() {
        XCTAssertEqual(RGBColor(red: 4, green: -2, blue: .nan), RGBColor(red: 1, green: 0, blue: 0))
    }

    func testLegibleForeground() {
        XCTAssertEqual(RGBColor.black.legibleForeground, .white)
        XCTAssertEqual(RGBColor.white.legibleForeground, .black)
        XCTAssertEqual(Palette.yellow.legibleForeground, .black)
        XCTAssertEqual(Palette.gray.legibleForeground, .black)
        XCTAssertEqual(Palette.blue.legibleForeground, .white)
        XCTAssertEqual(Palette.purple.legibleForeground, .white)
    }

    func testForegroundAlwaysMeetsContrast() {
        for hex in stride(from: UInt32(0), through: 0xFFFFFF, by: 0x030507) {
            let color = RGBColor(hex: hex)
            XCTAssertGreaterThanOrEqual(color.contrastRatio(with: color.legibleForeground), 4.5, "\(hex)")
        }
    }

    func testSevenBulletPresets() {
        XCTAssertEqual(Palette.bullets.count, 7)
        XCTAssertEqual(Set(Palette.bullets).count, 7)
    }
}

final class SignLibraryTests: XCTestCase {
    func testStartsWithOneSelectedSign() {
        let library = SignLibrary()
        XCTAssertEqual(library.signs.count, 1)
        XCTAssertEqual(library.selectedID, library.signs[0].id)
        XCTAssertFalse(library.canDelete)
    }

    func testAddSelectsNewSign() {
        var library = SignLibrary()
        let sign = Sign(text: "Second")
        XCTAssertTrue(library.add(sign))
        XCTAssertEqual(library.signs.count, 2)
        XCTAssertEqual(library.selected, sign)
    }

    func testLimitOfTwentySigns() {
        var library = SignLibrary()
        while library.canAdd { library.add() }
        XCTAssertEqual(library.signs.count, 20)
        let selected = library.selectedID
        XCTAssertFalse(library.add())
        XCTAssertFalse(library.duplicate(selected))
        XCTAssertEqual(library.signs.count, 20)
        XCTAssertEqual(library.selectedID, selected)
    }

    func testInitTrimsToLimitAndDropsDuplicateIDs() {
        let signs = (0..<30).map { Sign(text: "\($0)") }
        XCTAssertEqual(SignLibrary(signs: signs).signs.count, 20)
        XCTAssertEqual(SignLibrary(signs: [signs[0], signs[0], signs[1]]).signs.count, 2)
        XCTAssertEqual(SignLibrary(signs: []).signs.count, 1)
    }

    func testUnknownSelectionFallsBackToFirst() {
        let signs = [Sign(text: "A"), Sign(text: "B")]
        XCTAssertEqual(SignLibrary(signs: signs, selectedID: UUID()).selectedID, signs[0].id)
        XCTAssertEqual(SignLibrary(signs: signs, selectedID: signs[1].id).selectedID, signs[1].id)
    }

    func testSelect() {
        var library = SignLibrary(signs: [Sign(text: "A"), Sign(text: "B")])
        XCTAssertTrue(library.select(library.signs[1].id))
        XCTAssertEqual(library.selected.text, "B")
        XCTAssertFalse(library.select(UUID()))
        XCTAssertEqual(library.selected.text, "B")
    }

    func testEditingSelectedSignKeepsItsIdentityAndRules() {
        var library = SignLibrary(signs: [Sign(text: "A"), Sign(text: "B")])
        let id = library.selectedID
        var edited = library.selected
        edited.id = UUID()
        edited.text = "1\n2\n3\n4"
        edited.bullets = []
        library.selected = edited
        XCTAssertEqual(library.selected.id, id)
        XCTAssertEqual(library.selected.text, "1\n2\n3 4")
        XCTAssertEqual(library.selected.bullets.count, 3)
        XCTAssertEqual(library.signs[1].text, "B")
    }

    func testDuplicateInsertsCopyAfterOriginal() {
        var library = SignLibrary(signs: [Sign(text: "A"), Sign(text: "B")])
        let original = library.signs[0]
        XCTAssertTrue(library.duplicate(original.id))
        XCTAssertEqual(library.signs.map(\.text), ["A", "A", "B"])
        XCTAssertNotEqual(library.signs[1].id, original.id)
        XCTAssertEqual(library.selectedID, library.signs[1].id)
    }

    func testDeleteMovesSelectionAndKeepsLastSign() {
        var library = SignLibrary(signs: [Sign(text: "A"), Sign(text: "B"), Sign(text: "C")])
        library.select(library.signs[2].id)
        XCTAssertTrue(library.delete(library.signs[2].id))
        XCTAssertEqual(library.selected.text, "B")
        XCTAssertTrue(library.delete(library.signs[0].id))
        XCTAssertEqual(library.selected.text, "B")
        XCTAssertFalse(library.delete(library.selectedID))
        XCTAssertEqual(library.signs.count, 1)
    }
}

final class SignStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        suiteName = "WaysideTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testEmptyStoreLoadsDefaultLibrary() {
        let library = SignStore(defaults: defaults).load()
        XCTAssertEqual(library.signs.count, 1)
    }

    func testSaveThenLoadRoundTrips() throws {
        let store = SignStore(defaults: defaults)
        var library = SignLibrary()
        library.add(Sign(text: "Night\nOwl", direction: .left, pointer: .icon, iconName: "moon.fill",
                         timeFormat: .twelveHour, leftBackground: Palette.purple))
        library.add(Sign(text: "Third"))
        library.select(library.signs[1].id)
        try store.save(library)

        let loaded = SignStore(defaults: defaults).load()
        XCTAssertEqual(loaded, library)
        XCTAssertEqual(loaded.selected.text, "Night\nOwl")
    }

    func testCorruptDataFallsBackToDefault() {
        defaults.set(Data("not json".utf8), forKey: SignStore.key)
        XCTAssertEqual(SignStore(defaults: defaults).load().signs.count, 1)
    }

    func testOversizedStoredLibraryIsTrimmed() throws {
        let signs = (0..<25).map { Sign(text: "\($0)") }
        let json = try JSONSerialization.data(withJSONObject: [
            "signs": try JSONSerialization.jsonObject(with: JSONEncoder().encode(signs)),
            "selectedID": signs[24].id.uuidString,
        ])
        defaults.set(json, forKey: SignStore.key)
        let loaded = SignStore(defaults: defaults).load()
        XCTAssertEqual(loaded.signs.count, 20)
        XCTAssertEqual(loaded.selectedID, signs[0].id)
    }

    @MainActor
    func testModelSavesAndReloadsWidgetsOnEveryEdit() {
        var reloads = 0
        let store = SignStore(defaults: defaults)
        let model = SignModel(store: store, reloadWidgets: { reloads += 1 })

        model.sign.text = "Changed"
        XCTAssertEqual(reloads, 1)
        XCTAssertEqual(store.load().selected.text, "Changed")

        model.sign.text = "Changed"
        XCTAssertEqual(reloads, 1, "No save when nothing changed")

        model.sign.direction = .down
        model.add()
        XCTAssertEqual(reloads, 3)
        XCTAssertEqual(model.saveCount, 3)
        XCTAssertEqual(store.load(), model.library)

        model.delete(model.library.selectedID)
        XCTAssertEqual(store.load().signs.count, 1)
        XCTAssertEqual(store.load().selected.direction, .down)
    }
}

final class ClockTextTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func date(hour: Int, minute: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 3, day: 4, hour: hour, minute: minute))!
    }

    func testTwentyFourHour() {
        let clock = ClockText(date: date(hour: 21, minute: 41), format: .twentyFourHour, calendar: calendar)
        XCTAssertEqual(clock, ClockText(date: date(hour: 21, minute: 41), format: .twentyFourHour, calendar: calendar))
        XCTAssertEqual(clock.digits, "21:41")
        XCTAssertNil(clock.period)
        XCTAssertEqual(ClockText(date: date(hour: 0, minute: 5), format: .twentyFourHour, calendar: calendar).digits, "00:05")
    }

    func testTwelveHour() {
        let evening = ClockText(date: date(hour: 21, minute: 41), format: .twelveHour, calendar: calendar)
        XCTAssertEqual(evening.digits, "09:41")
        XCTAssertEqual(evening.period, "PM")
        let midnight = ClockText(date: date(hour: 0, minute: 0), format: .twelveHour, calendar: calendar)
        XCTAssertEqual(midnight.digits, "12:00")
        XCTAssertEqual(midnight.period, "AM")
        let noon = ClockText(date: date(hour: 12, minute: 30), format: .twelveHour, calendar: calendar)
        XCTAssertEqual(noon.digits, "12:30")
        XCTAssertEqual(noon.period, "PM")
    }

    func testSystemFollowsLocale() {
        let afternoon = date(hour: 15, minute: 7)
        let us = ClockText(date: afternoon, format: .system, calendar: calendar, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(us.digits, "03:07")
        XCTAssertEqual(us.period, "PM")
        let de = ClockText(date: afternoon, format: .system, calendar: calendar, locale: Locale(identifier: "de_DE"))
        XCTAssertEqual(de.digits, "15:07")
        XCTAssertNil(de.period)
    }
}

final class DisplayLayoutTests: XCTestCase {
    func testPadAlwaysUsesPadLayout() {
        XCTAssertEqual(DisplayLayout.resolve(idiom: .pad, screen: CGSize(width: 1024, height: 768)), .pad)
        XCTAssertEqual(DisplayLayout.resolve(idiom: .pad, screen: CGSize(width: 744, height: 1133)), .pad)
    }

    func testSlabPhonesUseStandBy() {
        for size in [CGSize(width: 375, height: 667), CGSize(width: 402, height: 874), CGSize(width: 956, height: 440)] {
            XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: size), .standBy, "\(size)")
        }
    }

    func testSquatOuterScreenUsesTent() {
        XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: CGSize(width: 560, height: 400)), .tent)
        XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: CGSize(width: 400, height: 560)), .tent)
    }

    func testLargeInnerScreenUsesBook() {
        XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: CGSize(width: 800, height: 560)), .book)
        XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: CGSize(width: 560, height: 800)), .book)
    }

    func testEmptyScreenFallsBack() {
        XCTAssertEqual(DisplayLayout.resolve(idiom: .phone, screen: .zero), .standBy)
    }

    func testNightSchedule() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        func at(_ hour: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 3, day: 4, hour: hour))!
        }
        XCTAssertTrue(NightSchedule.isNight(at(21), calendar: calendar))
        XCTAssertTrue(NightSchedule.isNight(at(2), calendar: calendar))
        XCTAssertFalse(NightSchedule.isNight(at(7), calendar: calendar))
        XCTAssertFalse(NightSchedule.isNight(at(20), calendar: calendar))
    }
}

final class IconCatalogTests: XCTestCase {
    func testEverySymbolExistsAndIsUnique() {
        XCTAssertEqual(Set(IconCatalog.symbols).count, IconCatalog.symbols.count)
        for symbol in IconCatalog.symbols {
            XCTAssertNotNil(UIImage(systemName: symbol), symbol)
        }
        XCTAssertNotNil(UIImage(systemName: Sign.defaultIcon))
    }

    func testSearch() {
        XCTAssertEqual(IconCatalog.matching(""), IconCatalog.symbols)
        XCTAssertEqual(IconCatalog.matching("Bicycle"), ["bicycle"])
        XCTAssertTrue(IconCatalog.matching("cloud").contains("cloud.rain.fill"))
        XCTAssertTrue(IconCatalog.matching("zzz").isEmpty)
    }
}

final class WidgetForegroundTests: XCTestCase {
    private var lightSign: Sign {
        var sign = Sign()
        sign.setBackground(RGBColor(hex: 0xFFE9A8), for: .left)
        sign.setBackground(RGBColor(hex: 0xFFE9A8), for: .right)
        return sign
    }

    func testLightBackgroundGetsDarkContentWhenShown() {
        for side in [WidgetSide.left, .right] {
            let color = lightSign.foreground(for: side, showsBackground: true, isFullColor: true)
            XCTAssertLessThan(color.luminance, 0.2)
        }
    }

    func testContentIsWhiteWhenBackgroundIsDroppedOrRecolored() {
        let white = RGBColor(hex: 0xFFFFFF)
        for side in [WidgetSide.left, .right] {
            XCTAssertEqual(lightSign.foreground(for: side, showsBackground: false, isFullColor: true), white)
            XCTAssertEqual(lightSign.foreground(for: side, showsBackground: true, isFullColor: false), white)
            XCTAssertEqual(lightSign.foreground(for: side, showsBackground: false, isFullColor: false), white)
        }
    }

    func testDarkBackgroundKeepsWhiteContent() {
        let color = Sign().foreground(for: .left, showsBackground: true, isFullColor: true)
        XCTAssertGreaterThan(color.luminance, 0.8)
    }
}
