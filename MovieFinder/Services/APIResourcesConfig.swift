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
    let apiURL: String = "https://api.themoviedb.org/3/discover/movie"
    let apiKey: String = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJjYjlkN2E3YTE3ZDMyZTliYTg4YjRjNWQwNDZjM2NmMyIsIm5iZiI6MTMyODk2MDg0Ni4wLCJzdWIiOiI0ZjM2NTU0ZTE5YzI5NTNiYmEwMDExNTgiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.RWrhFRCkVTBEC8TyRUvGuE100L0yXOr6Nbk73ufgeJs"
}
