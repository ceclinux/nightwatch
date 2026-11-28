import Foundation

/// The moment the observing window opens, for the menu bar's animation (this branch, 1.9). The owner's ask, 27 November
/// 2026: when it has really arrived at the observing time, the menu-bar icon animates.
///
/// It is the clear window's start, less the same half hour the menu bar already counts as "tonight" (`Theme.icon`): from
/// half an hour before the window the icon is solid, and at the window's start it gives itself a little shake — which is
/// also when the heads-up alert says it is time. A window that has already begun is not an arrival.
public enum MenuBarReveal {
    /// How early the icon counts as tonight's, as `Theme.icon` does.
    public static let lead: TimeInterval = 30 * 60
    /// How long the shake runs.
    public static let duration: TimeInterval = 1.1

    /// True for `duration` seconds from the moment the window opens, less the lead.
    public static func isRevealing(plan: NightPlan?, now: Date) -> Bool {
        guard let start = plan?.primary?.start else { return false }
        let opened = start.addingTimeInterval(-lead)
        return now >= opened && now < opened.addingTimeInterval(duration)
    }

    /// How far into the shake, 0 to 1, or nil outside it: the menu bar turns this into a rock and a small hop.
    public static func progress(plan: NightPlan?, now: Date) -> Double? {
        guard let start = plan?.primary?.start else { return nil }
        let opened = start.addingTimeInterval(-lead)
        let t = now.timeIntervalSince(opened) / duration
        return t >= 0 && t < 1 ? t : nil
    }
}
