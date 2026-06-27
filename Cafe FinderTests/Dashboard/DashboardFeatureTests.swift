import ComposableArchitecture
import CoreLocation
import Testing
@testable import Cafe_Finder

@Suite("DashboardFeature")
@MainActor
struct DashboardFeatureTests {
  @Test
  func onAppearStartsLoadingWhenCafesEmpty() async {
    let store = TestStore(initialState: DashboardFeature.State()) {
      DashboardFeature()
    } withDependencies: {
      $0.locationClient = LocationClient(requestLocation: { DashboardTestFixtures.location })
      $0.googlePlacesClient = GooglePlacesClient(
        fetchNearbyCafes: { _, _ in DashboardTestFixtures.cafes }
      )
    }

    await store.send(.onAppear) {
      $0.isLoading = true
      $0.errorMessage = nil
    }

    await store.receive(\.loadCafesResponse.success) {
      $0.isLoading = false
      $0.cafes = DashboardTestFixtures.cafes
      $0.mapRegion = MapRegion(location: DashboardTestFixtures.location)
      $0.errorMessage = nil
    }
  }

  @Test
  func onAppearDoesNothingWhenCafesAlreadyLoaded() async {
    let store = TestStore(initialState: DashboardTestFixtures.loadedState) {
      DashboardFeature()
    }

    await store.send(.onAppear)
  }

  @Test
  func refreshReloadsCafes() async {
    let store = TestStore(
      initialState: DashboardFeature.State(
        cafes: DashboardTestFixtures.cafes,
        errorMessage: "Stale error"
      )
    ) {
      DashboardFeature()
    } withDependencies: {
      $0.locationClient = LocationClient(requestLocation: { DashboardTestFixtures.location })
      $0.googlePlacesClient = GooglePlacesClient(
        fetchNearbyCafes: { _, _ in DashboardTestFixtures.cafes }
      )
    }

    await store.send(.refreshTapped) {
      $0.isLoading = true
      $0.errorMessage = nil
    }

    await store.receive(\.loadCafesResponse.success) {
      $0.isLoading = false
      $0.cafes = DashboardTestFixtures.cafes
      $0.mapRegion = MapRegion(location: DashboardTestFixtures.location)
    }
  }

  @Test
  func loadFailureShowsErrorMessage() async {
    let store = TestStore(initialState: DashboardFeature.State()) {
      DashboardFeature()
    } withDependencies: {
      $0.locationClient = LocationClient(requestLocation: { throw DashboardTestFixtures.locationError })
      $0.googlePlacesClient = GooglePlacesClient(fetchNearbyCafes: { _, _ in [] })
    }

    await store.send(.onAppear) {
      $0.isLoading = true
    }

    await store.receive(\.loadCafesResponse.failure) {
      $0.isLoading = false
      $0.errorMessage = "Location unavailable"
    }
  }

  @Test
  func emptyResultsShowMessage() async {
    let store = TestStore(initialState: DashboardFeature.State()) {
      DashboardFeature()
    } withDependencies: {
      $0.locationClient = LocationClient(requestLocation: { DashboardTestFixtures.location })
      $0.googlePlacesClient = GooglePlacesClient(fetchNearbyCafes: { _, _ in [] })
    }

    await store.send(.onAppear) {
      $0.isLoading = true
    }

    await store.receive(\.loadCafesResponse.success) {
      $0.isLoading = false
      $0.cafes = []
      $0.mapRegion = MapRegion(location: DashboardTestFixtures.location)
      $0.errorMessage = "No cafes found nearby. Try again in a different area."
    }
  }

  @Test
  func searchFiltersCafesByName() async {
    var state = DashboardTestFixtures.loadedState
    state.searchText = "Harbour"

    #expect(state.filteredCafes.count == 1)
    #expect(state.filteredCafes.first?.name == "Harbour Coffee")
  }

  @Test
  func searchFiltersCafesByAddress() async {
    var state = DashboardTestFixtures.loadedState
    state.searchText = "High Street"

    #expect(state.filteredCafes.count == 1)
    #expect(state.filteredCafes.first?.name == "Bean & Leaf")
  }

  @Test
  func bindingUpdatesSearchText() async {
    let store = TestStore(initialState: DashboardTestFixtures.loadedState) {
      DashboardFeature()
    }

    await store.send(\.binding.searchText, "Bean") {
      $0.searchText = "Bean"
    }

    #expect(store.state.filteredCafes.count == 1)
    #expect(store.state.filteredCafes.first?.name == "Bean & Leaf")
  }
}
