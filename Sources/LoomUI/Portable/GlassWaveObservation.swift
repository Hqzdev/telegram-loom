import Foundation

final class LoomGlassWaveObservation {
    private let observers: [(NotificationCenter, NSObjectProtocol)]

    init(sources: [(NotificationCenter, Notification.Name)], refresh: @escaping () -> Void) {
        observers = sources.map { center, name in
            let token = center.addObserver(forName: name, object: nil, queue: .main) { _ in refresh() }
            return (center, token)
        }
    }

    deinit {
        for (center, token) in observers { center.removeObserver(token) }
    }
}
