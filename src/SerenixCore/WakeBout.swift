import Foundation

/// One unbroken stretch of wake of at least 5 minutes inside a Sleep Period, between Sleep Onset
/// and Final Wake (GLOSSARY, spec 012, #84).
public struct WakeBout: Equatable, Codable, Sendable {
    /// Shortest unbroken wake stretch kept as a Wake Bout (NSF awakening threshold; spec 012, #84).
    public static let minimumMinutes = 5

    /// UTC: its first wake minute.
    public let start: Date
    /// How many whole minutes it lasted.
    public let minutes: Int

    /// UTC: when it ended, `minutes` after `start`.
    public var end: Date { start + Double(minutes) * MotionMinutes.secondsPerMinute }

    public init(start: Date, minutes: Int) {
        self.start = start
        self.minutes = minutes
    }

    /// Each run of at least `minimumMinutes` minutes not asleep, oldest first, where
    /// `minuteIsAsleep[i]` is the minute starting `i` minutes after `sleepOnset`. Shorter wake runs
    /// still count against Time Asleep (spec 012, #84).
    static func bouts(in minuteIsAsleep: [Bool], from sleepOnset: Date) -> [WakeBout] {
        var bouts: [WakeBout] = []
        var runStart: Int?
        func closeRun(at end: Int) {
            guard let start = runStart else { return }
            let length = end - start
            if length >= minimumMinutes {
                let offset = Double(start) * MotionMinutes.secondsPerMinute
                bouts.append(WakeBout(start: sleepOnset + offset, minutes: length))
            }
            runStart = nil
        }
        for (index, isAsleep) in minuteIsAsleep.enumerated() {
            if isAsleep {
                closeRun(at: index)
            } else if runStart == nil {
                runStart = index
            }
        }
        // A Sleep Period ends asleep, so no run is left open; closed anyway for any other input.
        closeRun(at: minuteIsAsleep.count)
        return bouts
    }
}
