import ComposableArchitecture
import DesignSystem
import SnapshotTesting
import SwiftUI
import Testing
@testable import Cafe_Finder

/// Visual regression tests for the dashboard screen.
///
/// To record new reference images, change `.snapshots(record: .failed)` to
/// `.snapshots(record: .all)` on the suite, run once, then revert.
@Suite(.serialized, .snapshots(record: .failed))
@MainActor
struct DashboardSnapshotTests {
  init() {
    DesignSystem.configure(theme: .default, appearanceMode: .light)
  }

  @Test func dashboardWithCafesLight() {
    let view = dashboardView(state: DashboardTestFixtures.loadedState)
      .designThemeMode(.light)

    assertSnapshot(
      of: view,
      as: .image(layout: .sizeThatFits),
      named: "dashboard-cafes-light"
    )
  }

  @Test func dashboardLoadingLight() {
    var state = DashboardFeature.State()
    state.isLoading = true

    let view = dashboardView(state: state)
      .designThemeMode(.light)

    assertSnapshot(
      of: view,
      as: .image(layout: .sizeThatFits),
      named: "dashboard-loading-light"
    )
  }

  @Test func dashboardEmptySearchLight() {
    var state = DashboardTestFixtures.loadedState
    state.searchText = "No match"

    let view = dashboardView(state: state)
      .designThemeMode(.light)

    assertSnapshot(
      of: view,
      as: .image(layout: .sizeThatFits),
      named: "dashboard-empty-search-light"
    )
  }

  @Test func dashboardErrorLight() {
    let view = dashboardView(
      state: DashboardFeature.State(
        errorMessage: "Location access is off. Enable it in Settings to find cafes near you."
      )
    )
    .designThemeMode(.light)

    assertSnapshot(
      of: view,
      as: .image(layout: .sizeThatFits),
      named: "dashboard-error-light"
    )
  }

  private func dashboardView(state: DashboardFeature.State) -> some View {
    DashboardView(
      store: Store(initialState: state) {
        DashboardFeature()
      }
    )
    .frame(width: 390, height: 844)
  }
}
