//
//  MovieListRepository.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import Foundation
import CoreData

protocol MovieListRepository {
    func getMovies(page: Int) async throws -> MovieResult
}

struct DefaultMovieListRepository: MovieListRepository {
    let networking: Networking
    let apiResourcesConfig: APIResourcesConfig
    let coredataStack: CoreDataStack
    
    func getMovies(page: Int = 1) async throws -> MovieResult {
        let localMovies = try await fetchLocalMovie(at: page)
        if localMovies.isEmpty {
            let remoteMovieResult = try await fetchRemoteMovies(at: page)
            for movie in remoteMovieResult.movies {
                try await saveMovies(movie, to: page)
            }
            try await upsertPageInfo(totalPages: remoteMovieResult.totalPages)
            return MovieResult(page: remoteMovieResult.page, totalPages: remoteMovieResult.totalPages, movies: remoteMovieResult.movies)
        }
        if let totalPages = try await fetchLocalPageInfo()?.totalPages {
            return MovieResult(page: page, totalPages: Int(totalPages), movies: localMovies.map({ Movie($0) }))
        } else {
            try await upsertPageInfo(totalPages: 1)
            return MovieResult(page: page, totalPages: 1, movies: localMovies.map({ Movie($0) }))
        }
        
    }
    
    private func fetchRemoteMovies(at page: Int) async throws -> MovieResult {
        let endpoint = GetMoviesEndpoint(apiResourcesConfig: apiResourcesConfig, page: page)
        let movieResultDTO: MovieResultDTO = try await networking.data(from: endpoint)
        return MovieResult(page: movieResultDTO.page, totalPages: movieResultDTO.totalPages, movies: movieResultDTO.results.map({ Movie($0) }))
    }
    
    private func fetchLocalMovie(at page: Int) async throws -> [MovieEntity] {
        let fetchRequest = NSFetchRequest<MovieEntity>(entityName: "Movie")
        fetchRequest.predicate = NSPredicate(format: "page == %d", page)
        return try await coredataStack.fetch(fetchRequest)
    }
    
    private func saveMovies(_ movie: Movie, to page: Int) async throws {
        let context = try await coredataStack.getContext()
        await context.perform {
            let movieEntity = MovieEntity(context: context)
            movieEntity.id = Int32(movie.id)
            movieEntity.title = movie.title
            movieEntity.overview = movie.overview
            movieEntity.posterPath = movie.posterPath
            movieEntity.popularity = movie.popularity
            movieEntity.page = Int32(page)
            movieEntity.releaseDate = movie.releaseDate
            movieEntity.voteAverage = movie.voteAverage
        }
        try await coredataStack.saveContext()
    }
    
    private func upsertPageInfo(currentPage: Int = 0, totalPages: Int) async throws {
        let fetchRequest = NSFetchRequest<PageInfoEntity>(entityName: "PageInfo")
        let context = try await coredataStack.getContext()
        guard let currentPageInfo = try await coredataStack.fetch(fetchRequest).first else {
            await context.perform {
                let pageInfo = PageInfoEntity(context: context)
                pageInfo.currentPage = Int32(currentPage)
                pageInfo.totalPages = Int32(totalPages)
            }
            try await coredataStack.saveContext()
            return
        }
        await context.perform {
            currentPageInfo.currentPage = Int32(currentPage)
            currentPageInfo.totalPages = Int32(totalPages)
        }
        try await coredataStack.saveContext()
    }
    
    private func fetchLocalPageInfo() async throws -> PageInfoEntity? {
        let fetchRequest = NSFetchRequest<PageInfoEntity>(entityName: "PageInfo")
        return try await coredataStack.fetch(fetchRequest).first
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
    }
}

private extension Movie {
    init(_ movieDTO: MovieDTO) {
        self.id = movieDTO.id
        self.overview = movieDTO.overview
        self.popularity = movieDTO.popularity
        self.posterPath = movieDTO.posterPath
        self.releaseDate = movieDTO.releaseDate
        self.title = movieDTO.title
        self.voteAverage = movieDTO.voteAverage
    }
}

private extension PageInfo {
    init (_ pageInfoEntity: PageInfoEntity) {
        self.currentPage = Int(pageInfoEntity.currentPage)
        self.totalPages = Int(pageInfoEntity.totalPages)
    }
}

extension DIContainer {
    func makeMovieListRepository() -> MovieListRepository {
        DefaultMovieListRepository(
            networking: makeNetworking(),
            apiResourcesConfig: makeAPIResourcesConfig(),
            coredataStack: makeCoreDataStack()
        )
    }
}

protocol MovieDetailsRepository {
    func getMovieDetails(id: Int) async throws -> MovieDetails
}

struct DefaultMovieDetailsRepository: MovieDetailsRepository {
    let networking: Networking
    let baseURL: URL
    
    func getMovieDetails(id: Int) async throws -> MovieDetails {
//        let movieDetails: MovieDetailDTO = try await networking.data(from: baseURL)
//        return MovieDetails(movieDetails)
        MovieDetails()
    }
}

private extension MovieDetails {
    init (_ movieDetailDTO: MovieDetailDTO) {
        
    }
}



struct MovieDetailDTO: Decodable {
    
}
