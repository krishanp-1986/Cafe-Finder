//
//  Cafe_FinderApp.swift
//  Cafe Finder
//

import DesignSystem
import SwiftUI

@main
struct Cafe_FinderApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    DesignSystem.configure(theme: .default, appearanceMode: .system)
                }
        }
    }
}
