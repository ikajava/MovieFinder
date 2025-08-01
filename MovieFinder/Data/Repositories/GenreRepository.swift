//
//  GenreRepository.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import CoreData

protocol GenreRepository {
    func getGenres() async throws -> [Genre]
    func getGenres(by ids: [Int]) async throws -> [Genre]
}

struct DefaultGenreRepository: GenreRepository {
    let networking: Networking
    let localDataSource: LocalDataSource
    let apiResourcesConfig: APIResourcesConfig
    
    func getGenres(by ids: [Int]) async throws -> [Genre] {
        let genres = try await getGenres()
        return genres.filter({ids.contains($0.id)})
    }
    
    func getGenres() async throws -> [Genre] {
        let localGenres = try await localDataSource.fetchLocalGenres()
        if localGenres.isEmpty {
            let endpoint = GenreListEndpoint(apiResourcesConfig: apiResourcesConfig)
            let genresResult: GenreResultDTO = try await networking.data(from: endpoint)
            let genres = genresResult.genres.map({ Genre($0)})
            for genre in genres {
                try await localDataSource.upsertGenres(genre)
            }
            return genres
        }
        return localGenres.map({ Genre($0 )})
    }
}

private extension Genre {
    init(_ genreDTO: GenreDTO) {
        self.id = genreDTO.id
        self.name = genreDTO.name
    }
    
    init(_ genreEntity: GenreEntity) {
        self.id = Int(genreEntity.id)
        self.name = genreEntity.title ?? ""
    }
}
