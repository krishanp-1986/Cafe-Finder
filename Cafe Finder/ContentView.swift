//
//  ContentView.swift
//  Cafe Finder
//

import ComposableArchitecture
import SwiftUI

struct ContentView: View {
  var body: some View {
    if UITesting.isEnabled {
      DashboardView(
        store: Store(initialState: DashboardFeature.State(cafes: Cafe.previewSamples)) {
          DashboardFeature()
        } withDependencies: {
          $0.locationClient = .previewValue
          $0.googlePlacesClient = .previewValue
        }
      )
    } else {
      DashboardView(
        store: Store(initialState: DashboardFeature.State()) {
          DashboardFeature()
        }
      )
    }
  }
}

#Preview {
  ContentView()
}
