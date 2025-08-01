//
//  AppCoordinator.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

final class AppCoordinator: ObservableObject {
    private let container: DIContainer
    
    @Published var path = NavigationPath()
    
    init(container: DIContainer) {
        self.container = container
    }

    @MainActor
    @ViewBuilder
    func view(for screen: Screen) -> some View {
        switch screen {
        case .movieList:
            MovieListView(diContainer: container)
        case .movieDetails(let id):
            MovieDetailsView(diContainer: container, movieId: id)
        }
    }
}

extension AppCoordinator: AppRouting {
    
    func push(_ screen: Screen) {
        path.append(screen)
    }
}
