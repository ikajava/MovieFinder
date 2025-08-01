//
//  APIResourcesConfig.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//

protocol APIResourcesConfig {
    var resourcesURL: String { get }
    var apiURL: String { get }
    var apiKey: String { get }
}

struct DefaultAPIResourcesConfig: APIResourcesConfig {
    let resourcesURL: String = "https://image.tmdb.org/t/p/w500"
    let apiURL: String = "https://api.themoviedb.org/3"
    let apiKey: String = ""
}
