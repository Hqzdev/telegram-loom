import XCTest
import LoomCore
@testable import LoomUI

final class GlassWaveObservationTests: XCTestCase {
    private final class Monitor: LoomEventMonitor {
        private(set) var cancellations = 0

        func cancel() { cancellations += 1 }
    }

    func testReleasingOneWaveLeavesTheOtherSubscribed() {
        let center = NotificationCenter()
        let activity = [Notification.Name("active"), Notification.Name("inactive")]
        let first = Monitor()
        let second = Monitor()
        var refreshes = 0
        func observe(_ monitor: Monitor) -> LoomGlassWaveObservation {
            LoomGlassWaveObservation(center: center, activity: activity, motion: monitor) { refreshes += 1 }
        }
        withExtendedLifetime(observe(second)) {
            withExtendedLifetime(observe(first)) {
                center.post(name: activity[0], object: nil)
                XCTAssertEqual(refreshes, 2)
            }
            XCTAssertEqual(first.cancellations, 1)
            XCTAssertEqual(second.cancellations, 0)
            center.post(name: activity[1], object: nil)
            XCTAssertEqual(refreshes, 3)
        }
        XCTAssertEqual(second.cancellations, 1)
        center.post(name: activity[0], object: nil)
        XCTAssertEqual(refreshes, 3)
    }
}
