import Foundation

nonisolated extension Occasion {
    /// The next day on or after `date` this holiday falls on, at the start of that day in `calendar`'s time
    /// zone. `nil` for personal occasions, which have no fixed day.
    ///
    /// The days gifts are given in Germany: Christmas Eve, Western Easter Sunday, the first day of Hanukkah,
    /// Purim and the Eids, Newroz on 21 March.
    func nextDate(onOrAfter date: Date, calendar: Calendar = .current) -> Date? {
        let startOfDay = calendar.startOfDay(for: date)
        switch self {
        case .christmas: return Self.next(month: 12, day: 24, in: .gregorian, after: startOfDay, calendar: calendar)
        case .newroz: return Self.next(month: 3, day: 21, in: .gregorian, after: startOfDay, calendar: calendar)
        case .easter: return Self.nextEaster(onOrAfter: startOfDay, calendar: calendar)
        // Hebrew months count from Tishri: Kislev is the 3rd. Adar is the 7th; in leap years the 6th is Adar I
        // and Purim falls in Adar II, still the 7th.
        case .hanukkah: return Self.next(month: 3, day: 25, in: .hebrew, after: startOfDay, calendar: calendar)
        case .purim: return Self.next(month: 7, day: 14, in: .hebrew, after: startOfDay, calendar: calendar)
        // 1 Shawwal and 10 Dhu al-Hijjah.
        case .eidAlFitr: return Self.next(month: 10, day: 1, in: .islamicUmmAlQura, after: startOfDay, calendar: calendar)
        case .eidAlAdha: return Self.next(month: 12, day: 10, in: .islamicUmmAlQura, after: startOfDay, calendar: calendar)
        case .birthday, .wedding, .anniversary, .housewarming, .barBatMitzvah, .schoolEnrollment, .exam, .thanks, .other:
            return nil
        }
    }

    /// Whether the computed day may be off by one: the Eids begin with the sighting of the new moon, which the
    /// Umm al-Qura calendar can only predict.
    var hasApproximateDate: Bool {
        self == .eidAlFitr || self == .eidAlAdha
    }

    private static func next(
        month: Int, day: Int, in identifier: Calendar.Identifier, after startOfDay: Date, calendar: Calendar
    ) -> Date? {
        var other = Calendar(identifier: identifier)
        other.timeZone = calendar.timeZone
        return other.nextDate(
            after: startOfDay.addingTimeInterval(-1),
            matching: DateComponents(month: month, day: day),
            matchingPolicy: .nextTime
        )
    }

    private static func nextEaster(onOrAfter startOfDay: Date, calendar: Calendar) -> Date? {
        let year = calendar.component(.year, from: startOfDay)
        for candidate in [year, year + 1] {
            if let easter = easterSunday(in: candidate, calendar: calendar), easter >= startOfDay {
                return easter
            }
        }
        return nil
    }

    /// Western Easter Sunday by the anonymous Gregorian algorithm (Meeus/Jones/Butcher).
    static func easterSunday(in year: Int, calendar: Calendar = .current) -> Date? {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = (h + l - 7 * m + 114) % 31 + 1
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        return gregorian.date(from: DateComponents(year: year, month: month, day: day))
    }
}

/// The day a gift is due, and where that day comes from.
nonisolated struct GiftDue: Equatable {
    enum Source: Equatable {
        /// The date the user set for the gift.
        case own
        /// The next birthday of the gift's recipients.
        case birthday
        /// The next day of the gift's holiday.
        case holiday(Occasion)
    }

    let date: Date
    let source: Source

    /// Whether the date may be off by a day (see `Occasion.hasApproximateDate`).
    var isApproximate: Bool {
        if case .holiday(let occasion) = source { occasion.hasApproximateDate } else { false }
    }

    var isAutomatic: Bool { source != .own }
}

extension Gift {
    /// The day the gift is due: its own date if it has one. Otherwise, for a gift not given yet, the next
    /// birthday of its recipients (the nearest, if there are several) when its occasion is a birthday, or the
    /// next day of its holiday. `nil` when none applies.
    func due(from date: Date = .now, calendar: Calendar = .current) -> GiftDue? {
        if let giftDate {
            return GiftDue(date: giftDate, source: .own)
        }
        guard status != .given else { return nil }
        return Self.automaticDue(occasion: occasion, recipients: recipients ?? [], from: date, calendar: calendar)
    }

    /// The date a gift for `occasion` and `recipients` gets when it has none of its own. Shared with the gift
    /// form, which shows it before the gift is saved.
    static func automaticDue(
        occasion: Occasion?, recipients: [Person], from date: Date = .now, calendar: Calendar = .current
    ) -> GiftDue? {
        switch occasion {
        case .birthday:
            let next = recipients.compactMap { $0.nextBirthday(from: date, calendar: calendar) }.min()
            return next.map { GiftDue(date: $0, source: .birthday) }
        case let holiday?:
            return holiday.nextDate(onOrAfter: date, calendar: calendar).map { GiftDue(date: $0, source: .holiday(holiday)) }
        case nil:
            return nil
        }
    }
}
