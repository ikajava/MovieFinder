//
//  SearchMoviesEndpoint.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import Foundation

struct SearchMoviesEndpoint: Endpoint {
    let apiResourcesConfig: APIResourcesConfig
    let path: String = "/search/movie"
    let query: String
        
    func makeURL() throws -> URL {
        guard var components = URLComponents(string: apiResourcesConfig.apiURL + path, encodingInvalidCharacters: false) else {
            throw URLError(.badURL)
        }
        components.queryItems = [
            .init(name: "query", value: "\(query)"),
            .init(name: "include_adults", value: "false"),
            .init(name: "include_video", value: "false"),
            .init(name: "language", value: "en-US")
        ]
        guard let compoundURL = components.url else {
            throw URLError(.badURL)
        }
        return compoundURL
    }
}
