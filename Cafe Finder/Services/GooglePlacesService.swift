import CoreLocation
import Foundation

enum GooglePlacesError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            "Add your Google Places API key to Info.plist (GOOGLE_PLACES_API_KEY)."
        case .invalidResponse:
            "Could not read the response from Google Places."
        case .apiError(let message):
            message
        }
    }
}

struct GooglePlacesService {
    private let session: URLSession
    private let apiKey: String
    private let endpoint = URL(string: "https://places.googleapis.com/v1/places:searchNearby")!

    init(session: URLSession = .shared) {
        self.session = session
        self.apiKey = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_PLACES_API_KEY") as? String ?? ""
    }

    func fetchNearbyCafes(near location: CLLocation, radiusMeters: Int = 1_500) async throws -> [Cafe] {
        guard !apiKey.isEmpty, apiKey != "YOUR_API_KEY_HERE" else {
            throw GooglePlacesError.missingAPIKey
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "X-Goog-Api-Key")
        request.setValue(
            "places.id,places.displayName,places.formattedAddress,places.location,places.rating",
            forHTTPHeaderField: "X-Goog-FieldMask"
        )

        let body = NearbySearchRequest(
            includedTypes: ["cafe"],
            maxResultCount: 20,
            locationRestriction: .init(
                circle: .init(
                    center: .init(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude
                    ),
                    radius: Double(radiusMeters)
                )
            )
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GooglePlacesError.invalidResponse
        }

        if !(200 ... 299).contains(http.statusCode) {
            if let apiError = try? JSONDecoder().decode(PlacesAPIErrorResponse.self, from: data) {
                throw GooglePlacesError.apiError(apiError.error.message)
            }
            let body = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw GooglePlacesError.apiError(body)
        }

        let decoded = try JSONDecoder().decode(NearbySearchResponse.self, from: data)

        return (decoded.places ?? []).map { place in
            Cafe(
                id: place.id,
                name: place.displayName.text,
                address: place.formattedAddress ?? "Address unavailable",
                coordinate: CLLocationCoordinate2D(
                    latitude: place.location.latitude,
                    longitude: place.location.longitude
                ),
                rating: place.rating
            )
        }
        .map { $0.withDistance(from: location) }
        .sorted { ($0.distanceMeters ?? .greatestFiniteMagnitude) < ($1.distanceMeters ?? .greatestFiniteMagnitude) }
    }
}

private struct NearbySearchRequest: Encodable {
    let includedTypes: [String]
    let maxResultCount: Int
    let locationRestriction: LocationRestriction

    struct LocationRestriction: Encodable {
        let circle: Circle

        struct Circle: Encodable {
            let center: Coordinate
            let radius: Double

            struct Coordinate: Encodable {
                let latitude: Double
                let longitude: Double
            }
        }
    }
}

private struct NearbySearchResponse: Decodable {
    let places: [PlaceResult]?
}

private struct PlaceResult: Decodable {
    let id: String
    let displayName: LocalizedText
    let formattedAddress: String?
    let location: PlaceLocation
    let rating: Double?
}

private struct LocalizedText: Decodable {
    let text: String
}

private struct PlaceLocation: Decodable {
    let latitude: Double
    let longitude: Double
}

private struct PlacesAPIErrorResponse: Decodable {
    let error: PlacesAPIError
}

private struct PlacesAPIError: Decodable {
    let message: String
}
