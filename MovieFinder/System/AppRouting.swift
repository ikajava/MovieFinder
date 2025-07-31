//
//  RouterKey.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

protocol AppRouting {
    var path: NavigationPath { get }
    func push(_ screen: Screen)
}

private struct RouterKey: EnvironmentKey {
    static let defaultValue: AppRouting = AppCoordinator(container: DIContainer())
}

extension EnvironmentValues {
    var router: AppRouting {
        get { self[RouterKey.self] }
        set { self[RouterKey.self] = newValue }
    }
}
