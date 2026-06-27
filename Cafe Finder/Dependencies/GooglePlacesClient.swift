import CoreLocation
import Dependencies
import Foundation

struct GooglePlacesClient: Sendable {
    var fetchNearbyCafes: @Sendable (CLLocation, Int) async throws -> [Cafe]
}

extension GooglePlacesClient: DependencyKey {
    static let liveValue = GooglePlacesClient(
        fetchNearbyCafes: { location, radius in
            try await GooglePlacesService().fetchNearbyCafes(near: location, radiusMeters: radius)
        }
    )

    static let previewValue = GooglePlacesClient(
        fetchNearbyCafes: { location, _ in
            await MainActor.run {
                Cafe.previewSamples.map { $0.withDistance(from: location) }
            }
        }
    )
}

extension DependencyValues {
    var googlePlacesClient: GooglePlacesClient {
        get { self[GooglePlacesClient.self] }
        set { self[GooglePlacesClient.self] = newValue }
    }
}
