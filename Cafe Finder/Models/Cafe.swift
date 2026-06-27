import CoreLocation
import Foundation
import MapKit

struct MapRegion: Equatable {
    var latitude: Double
    var longitude: Double
    var latitudeDelta: Double
    var longitudeDelta: Double

    init(location: CLLocation, latitudeDelta: Double = 0.03, longitudeDelta: Double = 0.03) {
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.latitudeDelta = latitudeDelta
        self.longitudeDelta = longitudeDelta
    }

    var coordinateRegion: MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
            span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)
        )
    }
}

struct Cafe: Identifiable, Equatable {
    let id: String
    let name: String
    let address: String
    let latitude: Double
    let longitude: Double
    let rating: Double?
    var distanceMeters: CLLocationDistance?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var distanceText: String? {
        guard let distanceMeters else { return nil }
        if distanceMeters < 1000 {
            return String(format: "%.0f m away", distanceMeters)
        }
        return String(format: "%.1f km away", distanceMeters / 1000)
    }

    static func == (lhs: Cafe, rhs: Cafe) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.address == rhs.address
            && lhs.latitude == rhs.latitude
            && lhs.longitude == rhs.longitude
            && lhs.rating == rhs.rating
            && lhs.distanceMeters == rhs.distanceMeters
    }
}

extension Cafe {
    init(
        id: String,
        name: String,
        address: String,
        coordinate: CLLocationCoordinate2D,
        rating: Double?,
        distanceMeters: CLLocationDistance? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.rating = rating
        self.distanceMeters = distanceMeters
    }

    func withDistance(from location: CLLocation) -> Cafe {
        var copy = self
        copy.distanceMeters = location.distance(from: CLLocation(
            latitude: latitude,
            longitude: longitude
        ))
        return copy
    }
}

#if DEBUG
extension Cafe {
    static let previewSamples: [Cafe] = [
        Cafe(
            id: "preview-1",
            name: "Harbour Coffee",
            address: "12 Sea Road, Folkestone",
            coordinate: CLLocationCoordinate2D(latitude: 51.0812, longitude: 1.1694),
            rating: 4.6,
            distanceMeters: 320
        ),
        Cafe(
            id: "preview-2",
            name: "Bean & Leaf",
            address: "44 High Street, Folkestone",
            coordinate: CLLocationCoordinate2D(latitude: 51.0798, longitude: 1.1742),
            rating: 4.3,
            distanceMeters: 780
        ),
    ]
}
#endif
