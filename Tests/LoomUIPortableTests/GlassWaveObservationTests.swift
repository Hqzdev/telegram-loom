import XCTest
@testable import LoomUI

final class GlassWaveObservationTests: XCTestCase {
    func testOnlyRegisteredCenterAndNamePairsRefresh() {
        let app = NotificationCenter()
        let display = NotificationCenter()
        let active = Notification.Name("active")
        let motion = Notification.Name("motion")
        var count = 0
        let observation = LoomGlassWaveObservation(sources: [(app, active), (display, motion)]) { count += 1 }
        withExtendedLifetime(observation) {
            app.post(name: motion, object: nil)
            display.post(name: active, object: nil)
            XCTAssertEqual(count, 0)
            app.post(name: active, object: nil)
            display.post(name: motion, object: nil)
            XCTAssertEqual(count, 2)
        }
    }

    func testReleasingOneWaveLeavesTheOtherSubscribed() {
        let center = NotificationCenter()
        let change = Notification.Name("change")
        var first = 0
        var second = 0
        let remaining = LoomGlassWaveObservation(sources: [(center, change)]) { second += 1 }
        withExtendedLifetime(remaining) {
            withExtendedLifetime(LoomGlassWaveObservation(sources: [(center, change)]) { first += 1 }) {
                center.post(name: change, object: nil)
            }
            center.post(name: change, object: nil)
        }
        XCTAssertEqual(first, 1)
        XCTAssertEqual(second, 2)
    }
}
