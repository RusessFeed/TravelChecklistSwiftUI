import XCTest
@testable import TravelChecklistSwiftUI

final class TripStoreTests: XCTestCase {
    func testAddingTripAndCompletingItem() {
        let suite = "TripStoreTests-\(UUID())"
        let defaults = UserDefaults(suiteName: suite)!
        let store = TripStore(defaults: defaults)
        store.addTrip(destination: "Казань", date: .now)

        let trip = store.trips[0]
        store.toggle(itemID: trip.items[0].id, in: trip.id)

        XCTAssertEqual(store.trips.count, 1)
        XCTAssertGreaterThan(store.trips[0].progress, 0)
        defaults.removePersistentDomain(forName: suite)
    }
}
