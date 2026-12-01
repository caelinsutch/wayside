/// SF Symbols offered in place of the arrow.
enum IconCatalog {
    static let symbols = [
        "bicycle", "figure.walk", "figure.run", "tram.fill", "bus.fill", "car.fill",
        "airplane", "ferry.fill", "sailboat.fill", "fuelpump.fill", "parkingsign", "map.fill",
        "house.fill", "building.2.fill", "bed.double.fill", "sofa.fill", "lamp.desk.fill", "door.left.hand.open",
        "cup.and.saucer.fill", "fork.knife", "wineglass.fill", "birthday.cake.fill", "cart.fill", "bag.fill",
        "gamecontroller.fill", "headphones", "music.note", "tv.fill", "film.fill", "camera.fill",
        "book.fill", "pencil", "paintbrush.fill", "hammer.fill", "wrench.and.screwdriver.fill", "scissors",
        "laptopcomputer", "desktopcomputer", "keyboard.fill", "terminal.fill", "printer.fill", "wifi",
        "sun.max.fill", "moon.fill", "cloud.fill", "cloud.rain.fill", "snowflake", "bolt.fill",
        "leaf.fill", "tree.fill", "flame.fill", "drop.fill", "pawprint.fill", "fish.fill",
        "heart.fill", "star.fill", "flag.fill", "bell.fill", "lock.fill", "key.fill",
        "exclamationmark.triangle.fill", "sos", "cross.case.fill", "figure.roll", "info.circle.fill", "questionmark.circle.fill",
        "dumbbell.fill", "soccerball", "basketball.fill", "tennis.racket", "trophy.fill", "globe.americas.fill",
    ]

    static func matching(_ query: String) -> [String] {
        let words = query.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber })
        guard !words.isEmpty else { return symbols }
        return symbols.filter { symbol in words.allSatisfy { symbol.contains($0) } }
    }

    /// "cup.and.saucer.fill" reads as "cup and saucer".
    static func name(for symbol: String) -> String {
        symbol.split(separator: ".").filter { $0 != "fill" }.joined(separator: " ")
    }
}
