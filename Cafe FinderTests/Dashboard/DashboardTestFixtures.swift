import CoreLocation
@testable import Cafe_Finder

enum DashboardTestFixtures {
    static let location = CLLocation(latitude: 51.0812, longitude: 1.1694)

    enum LocationError: LocalizedError {
        case unavailable

        var errorDescription: String? { "Location unavailable" }
    }

    static var locationError: LocationError { .unavailable }

    static let cafes: [Cafe] = [
        Cafe(
            id: "test-1",
            name: "Harbour Coffee",
            address: "12 Sea Road, Folkestone",
            coordinate: CLLocationCoordinate2D(latitude: 51.0812, longitude: 1.1694),
            rating: 4.6,
            distanceMeters: 320
        ),
        Cafe(
            id: "test-2",
            name: "Bean & Leaf",
            address: "44 High Street, Folkestone",
            coordinate: CLLocationCoordinate2D(latitude: 51.0798, longitude: 1.1742),
            rating: 4.3,
            distanceMeters: 780
        ),
    ]

    static var loadedState: DashboardFeature.State {
        DashboardFeature.State(
            cafes: cafes,
            mapRegion: MapRegion(location: location)
        )
    }
}
