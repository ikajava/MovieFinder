//
//  ContentView.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

struct ContentView: View {
    @StateObject private var coordinator = AppCoordinator(container: DIContainer())
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            coordinator.view(for: .movieList)
                .environment(\.router, coordinator)
                .navigationDestination(for: Screen.self) {
                    coordinator.view(for: $0)
                }
        }
    }
}
