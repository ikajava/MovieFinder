//
//  GenreListEndpoint.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import Foundation

struct GenreListEndpoint: Endpoint {
    let apiResourcesConfig: APIResourcesConfig
    let path: String = "/genre/movie/list"
    
    func makeURL() throws -> URL {
        guard var components = URLComponents(string: apiResourcesConfig.apiURL + path, encodingInvalidCharacters: false) else {
            throw URLError(.badURL)
        }
        components.queryItems = [
            URLQueryItem(name: "language", value: "en")
        ]
        guard let compoundURL = components.url else {
            throw URLError(.badURL)
        }
        return compoundURL
    }
}
