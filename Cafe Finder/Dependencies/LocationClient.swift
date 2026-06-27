import CoreLocation
import Dependencies
import Foundation

struct LocationClient: Sendable {
    var requestLocation: @Sendable () async throws -> CLLocation
}

enum LocationClientError: LocalizedError {
    case denied
    case unavailable

    var errorDescription: String? {
        switch self {
        case .denied:
            "Location access is off. Enable it in Settings to find cafes near you."
        case .unavailable:
            "Could not determine your location."
        }
    }
}

extension LocationClient: DependencyKey {
    static let liveValue = LocationClient(
        requestLocation: { try await LiveLocationProvider.shared.requestLocation() }
    )

    static let previewValue = LocationClient(
        requestLocation: {
            CLLocation(latitude: 51.0812, longitude: 1.1694)
        }
    )
}

extension DependencyValues {
    var locationClient: LocationClient {
        get { self[LocationClient.self] }
        set { self[LocationClient.self] = newValue }
    }
}

private final class LiveLocationProvider: NSObject, @unchecked Sendable {
    static let shared = LiveLocationProvider()

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func requestLocation() async throws -> CLLocation {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation?.resume(throwing: CancellationError())
            self.continuation = continuation

            switch manager.authorizationStatus {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                manager.requestLocation()
            case .denied, .restricted:
                self.continuation = nil
                continuation.resume(throwing: LocationClientError.denied)
            @unknown default:
                self.continuation = nil
                continuation.resume(throwing: LocationClientError.unavailable)
            }
        }
    }

    private func finish(with result: Result<CLLocation, Error>) {
        continuation?.resume(with: result)
        continuation = nil
    }
}

extension LiveLocationProvider: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard continuation != nil else { return }

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            finish(with: .failure(LocationClientError.denied))
        case .notDetermined:
            break
        @unknown default:
            finish(with: .failure(LocationClientError.unavailable))
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        finish(with: .success(location))
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(with: .failure(error))
    }
}
