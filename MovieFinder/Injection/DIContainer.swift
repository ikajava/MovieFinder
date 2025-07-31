//
//  AppState.swift
//  MovieFinder
//
//  Created by Ika on 28.07.2025.
//
import SwiftUI

struct DIContainer {
    
    func makeNetworking() -> Networking {
        DefaultNetworking(
            urlSession: configureURLSession(
                apiResourcesConfig: makeAPIResourcesConfig()
            )
        )
    }

    func makeCoreDataStack() -> CoreDataStack {
        DefaultCoreDataStack(modelName: "db_model", inMemory: false)
    }
    
    private func configureURLSession(apiResourcesConfig: APIResourcesConfig) -> URLSession {
        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = ["Authorization": "Bearer \(apiResourcesConfig.apiKey)"]
        let urlSession = URLSession(configuration: config)
        return urlSession
    }
}
