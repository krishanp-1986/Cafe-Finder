//
//  DashboardView.swift
//  Cafe Finder
//

import ComposableArchitecture
import DesignSystem
import MapKit
import SwiftUI

struct DashboardView: View {
    @Bindable var store: StoreOf<DashboardFeature>
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.md) {
                    searchBar
                    mapCard
                    cafeList
                }
                .padding(.top, Spacing.sm)
            }
            .background(Colors.backgroundPrimary)
            .accessibilityIdentifier("dashboard.root")
            .navigationTitle("Cafes near you")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.send(.refreshTapped)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityIdentifier("dashboard.refreshButton")
                    .disabled(store.isLoading)
                }
            }
            .refreshable {
                store.send(.refreshTapped)
            }
            .onAppear {
                store.send(.onAppear)
            }
            .onChange(of: store.mapRegion) { _, region in
                if let region {
                    cameraPosition = .region(region.coordinateRegion)
                }
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Colors.textTertiary)

            TextField("Search cafes", text: $store.searchText)
                .font(Typography.body)
                .foregroundStyle(Colors.textPrimary)
                .accessibilityIdentifier("dashboard.searchField")
        }
        .padding(Spacing.sm + 4)
        .background(Colors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: Radius.input))
        .padding(.horizontal, Spacing.md)
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Near your location")
                .font(Typography.sectionTitle)
                .foregroundStyle(Colors.textPrimary)
                .padding(.horizontal, Spacing.md)

            if TestEnvironment.isRunningUnitTests {
                mapPlaceholder
            } else {
                Map(position: $cameraPosition) {
                    UserAnnotation()

                    ForEach(store.cafes) { cafe in
                        Marker(cafe.name, coordinate: cafe.coordinate)
                            .tint(Colors.accent)
                    }
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: Radius.cardLarge))
                .padding(.horizontal, Spacing.md)
            }
        }
    }

    private var mapPlaceholder: some View {
        RoundedRectangle(cornerRadius: Radius.cardLarge)
            .fill(Colors.backgroundSecondary)
            .overlay {
                Image(systemName: "map")
                    .font(.title2)
                    .foregroundStyle(Colors.textTertiary)
            }
            .frame(height: 220)
            .padding(.horizontal, Spacing.md)
    }

    @ViewBuilder
    private var cafeList: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text("Cafes")
                    .font(Typography.sectionTitle)
                    .foregroundStyle(Colors.textPrimary)

                Spacer()

                if store.isLoading {
                    ProgressView()
                }
            }
            .padding(.horizontal, Spacing.md)

            if let errorMessage = store.errorMessage {
                Text(errorMessage)
                    .font(Typography.subtext)
                    .foregroundStyle(Colors.textSecondary)
                    .padding(.horizontal, Spacing.md)
            }

            if store.filteredCafes.isEmpty, !store.isLoading, store.errorMessage == nil {
                Text("No cafes match your search.")
                    .font(Typography.subtext)
                    .foregroundStyle(Colors.textTertiary)
                    .padding(.horizontal, Spacing.md)
            }

            ForEach(store.filteredCafes) { cafe in
                cafeRow(cafe)
                    .accessibilityIdentifier("dashboard.cafe.\(cafe.id)")
            }
        }
    }

    private func cafeRow(_ cafe: Cafe) -> some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "cup.and.saucer.fill")
                .foregroundStyle(Colors.accent)
                .font(Typography.body)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(cafe.name)
                    .font(Typography.body)
                    .foregroundStyle(Colors.textPrimary)

                Text(cafe.address)
                    .font(Typography.caption)
                    .foregroundStyle(Colors.textSecondary)
                    .lineLimit(2)

                HStack(spacing: Spacing.sm) {
                    if let rating = cafe.rating {
                        Label(String(format: "%.1f", rating), systemImage: "star.fill")
                            .font(Typography.caption)
                            .foregroundStyle(Colors.textSecondary)
                    }

                    if let distanceText = cafe.distanceText {
                        Text(distanceText)
                            .font(Typography.caption)
                            .foregroundStyle(Colors.textTertiary)
                    }
                }
            }

            Spacer()
        }
        .padding(Spacing.md)
        .background(Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.cardSmall))
        .shadow(color: .black.opacity(0.05), radius: 3, y: 1)
        .padding(.horizontal, Spacing.md)
    }
}

#Preview {
    DashboardView(
        store: Store(initialState: DashboardFeature.State(cafes: Cafe.previewSamples)) {
            DashboardFeature()
        }
    )
}
