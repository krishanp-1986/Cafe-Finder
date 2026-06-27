import ComposableArchitecture
import CoreLocation
import Foundation

@Reducer
struct DashboardFeature {
    @ObservableState
    struct State: Equatable {
        var searchText = ""
        var cafes: [Cafe] = []
        var isLoading = false
        var errorMessage: String?
        var mapRegion: MapRegion?

        var filteredCafes: [Cafe] {
            guard !searchText.isEmpty else { return cafes }
            return cafes.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
                    || $0.address.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case onAppear
        case refreshTapped
        case loadCafesResponse(TaskResult<LoadResult>)
    }

    struct LoadResult: Equatable {
        var mapRegion: MapRegion
        var cafes: [Cafe]
    }

    @Dependency(\.locationClient) var locationClient
    @Dependency(\.googlePlacesClient) var googlePlacesClient

    var body: some Reducer<State, Action> {
        BindingReducer()

        Reduce { state, action in
            switch action {
            case .binding:
                return .none

            case .onAppear:
                guard state.cafes.isEmpty else { return .none }
                return startLoading(into: &state)

            case .refreshTapped:
                return .merge(
                    .cancel(id: CancelID.loadCafes),
                    startLoading(into: &state)
                )

            case let .loadCafesResponse(.success(result)):
                state.isLoading = false
                state.cafes = result.cafes
                state.mapRegion = result.mapRegion
                state.errorMessage = result.cafes.isEmpty
                    ? "No cafes found nearby. Try again in a different area."
                    : nil
                return .none

            case let .loadCafesResponse(.failure(error)):
                state.isLoading = false
                state.errorMessage = error.localizedDescription
                return .none
            }
        }
    }

    private func startLoading(into state: inout State) -> Effect<Action> {
        state.isLoading = true
        state.errorMessage = nil

        return .run { send in
            await send(.loadCafesResponse(TaskResult {
                let location = try await locationClient.requestLocation()
                let cafes = try await googlePlacesClient.fetchNearbyCafes(location, 1_500)
                return await LoadResult(
                    mapRegion: MapRegion(location: location),
                    cafes: cafes
                )
            }))
        }
        .cancellable(id: CancelID.loadCafes)
    }
}

private enum CancelID {
    static let loadCafes = "DashboardFeature.loadCafes"
}
