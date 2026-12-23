import Foundation
import LoomCore

final class LoomGlassWaveObservation {
    private let center: NotificationCenter
    private let observers: [NSObjectProtocol]
    private let motion: LoomEventMonitor

    init(center: NotificationCenter, activity: [Notification.Name], motion: LoomEventMonitor, refresh: @escaping () -> Void) {
        self.center = center
        self.motion = motion
        observers = activity.map { name in
            center.addObserver(forName: name, object: nil, queue: .main) { _ in refresh() }
        }
    }

    deinit {
        observers.forEach(center.removeObserver)
        motion.cancel()
    }
}
