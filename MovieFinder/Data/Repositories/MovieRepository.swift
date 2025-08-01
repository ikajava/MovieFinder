//
//  MovieRepository.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import Foundation
import CoreData

enum EndpointType: String {
    case list
    case search
}

struct UserDefaultKeys {
    static let totalNumberOfPages = "totalNumberOfPages"
    static let totalNumberOfSearchPages = "totalNumberOfSearchPages"
}

protocol MovieRepository {
    func getMovie(by id: Int) async throws -> Movie?
    func getMovies(page: Int) async throws -> MovieResult
    func searchMovies(query: String, page: Int) async throws -> MovieResult
}

struct DefaultMovieRepository: MovieRepository {
    let networking: Networking
    let apiResourcesConfig: APIResourcesConfig
    let localDataSource: LocalDataSource
    let userDefaults: UserDefaults
    
    func getMovie(by id: Int) async throws -> Movie? {
        guard let movie = try await localDataSource.fetchLocalMovie(by: id) else { return nil }
        return Movie(movie)
    }
    
    func getMovies(page: Int = 1) async throws -> MovieResult {
        let localMovies = try await localDataSource.fetchLocalMovie(at: page, query: "", endpointType: .list)
        if localMovies.isEmpty {
            let remoteMovieResult = try await fetchRemoteMovies(at: page)
            for movie in remoteMovieResult.movies {
                try await localDataSource.upsertMovie(movie)
            }
            try await localDataSource.savePageInfo(page: page, query: "", endpointType: .list, movies: remoteMovieResult.movies)
            userDefaults.set(remoteMovieResult.totalPages, forKey: UserDefaultKeys.totalNumberOfPages)
            return MovieResult(
                page: remoteMovieResult.page,
                totalPages: remoteMovieResult.totalPages,
                movies: remoteMovieResult.movies
            )
        }
        let storedTotalPages = userDefaults.integer(forKey: UserDefaultKeys.totalNumberOfPages)
        return MovieResult(page: page, totalPages: storedTotalPages, movies: localMovies.map({ Movie($0) }))
    }
    
    private func fetchRemoteMovies(at page: Int) async throws -> MovieResult {
        let endpoint = DiscoverMoviesEndpoint(apiResourcesConfig: apiResourcesConfig, page: page)
        let movieResultDTO: MovieResultDTO = try await networking.data(from: endpoint)
        return MovieResult(page: movieResultDTO.page, totalPages: movieResultDTO.totalPages, movies: movieResultDTO.results.map({ Movie($0) }))
    }
    
    func searchMovies(query: String, page: Int = 1) async throws -> MovieResult {
        let localMovies = try await localDataSource.fetchLocalMovie(at: page, query: query, endpointType: .search)
        if localMovies.isEmpty {
            let remoteMovieResult = try await searchRemoteMovie(query: query)
            for movie in remoteMovieResult.movies {
                try await localDataSource.upsertMovie(movie)
            }
            try await localDataSource.savePageInfo(page: page, query: query, endpointType: .search, movies: remoteMovieResult.movies)
            userDefaults.set(remoteMovieResult.totalPages, forKey: UserDefaultKeys.totalNumberOfSearchPages)
            return MovieResult(page: remoteMovieResult.page, totalPages: remoteMovieResult.totalPages, movies: remoteMovieResult.movies)
        }
        let storedTotalPages = userDefaults.integer(forKey: UserDefaultKeys.totalNumberOfSearchPages)
        return MovieResult(page: page, totalPages: storedTotalPages, movies: localMovies.map({ Movie($0) }))
    }
    
    private func searchRemoteMovie(query: String) async throws -> MovieResult {
        let request = SearchMoviesEndpoint(apiResourcesConfig: apiResourcesConfig, query: query)
        let movieResultDTO: MovieResultDTO = try await networking.data(from: request)
        return MovieResult(
            page: movieResultDTO.page,
            totalPages: movieResultDTO.totalPages,
            movies: movieResultDTO.results.map({ Movie($0) })
        )
    }
}

private extension Movie {
    init(_ movieEntity: MovieEntity) {
        self.id = Int(movieEntity.id)
        self.overview = movieEntity.overview ?? ""
        self.popularity = movieEntity.popularity
        self.posterPath = movieEntity.posterPath ?? ""
        self.releaseDate = movieEntity.releaseDate ?? ""
        self.title = movieEntity.title ?? ""
        self.voteAverage = movieEntity.voteAverage
        let genreIds = movieEntity.genres as? Set<GenreEntity> ?? []
        self.genresIds = Array(genreIds).map({ Int($0.id) })
    }
}

private extension Movie {
    init(_ movieDTO: MovieDTO) {
        self.id = movieDTO.id
        self.overview = movieDTO.overview ?? ""
        self.popularity = movieDTO.popularity ?? 0.0
        self.posterPath = movieDTO.posterPath ?? ""
        self.releaseDate = movieDTO.releaseDate ?? ""
        self.title = movieDTO.title ?? ""
        self.voteAverage = movieDTO.voteAverage ?? 0.0
        self.genresIds = movieDTO.genreIds
    }
}

extension DIContainer {
    func makeMovieRepository() -> MovieRepository {
        DefaultMovieRepository(
            networking: makeNetworking(),
            apiResourcesConfig: makeAPIResourcesConfig(),
            localDataSource: makeLocalDataSource(),
            userDefaults: UserDefaults.standard
        )
    }
}

private extension MovieDetails {
    init (_ movieDetailDTO: MovieDetailDTO) {
        
    }
}



struct MovieDetailDTO: Decodable {
    
}
