//
//  DiscoverMoviesEndpoint.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import Foundation

struct DiscoverMoviesEndpoint: Endpoint {
    let apiResourcesConfig: APIResourcesConfig
    let path: String = "/discover/movie"
    let page: Int
    
    func makeURL() throws -> URL {
        guard var components = URLComponents(string: apiResourcesConfig.apiURL + path, encodingInvalidCharacters: false) else {
            throw URLError(.badURL)
        }
        components.queryItems = [
            .init(name: "include_adults", value: "false"),
            .init(name: "include_video", value: "false"),
            .init(name: "language", value: "en-US"),
            .init(name: "sort_by", value: "popularity.desc"),
            .init(name: "page", value: "\(page)")
        ]
        guard let compoundURL = components.url else {
            throw URLError(.badURL)
        }
        return compoundURL
    }
}
