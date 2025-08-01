//
//  LocalDataSource.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//
import CoreData

protocol LocalDataSource {
    func fetchLocalMovie(by id: Int) async throws -> MovieEntity?
    func fetchLocalMovie(at page: Int, query: String, endpointType: EndpointType) async throws -> [MovieEntity]
    func savePageInfo(page: Int, query: String, endpointType: EndpointType, movies: [Movie]) async throws
    func upsertMovie(_ movie: Movie) async throws
    func fetchLocalGenres() async throws -> [GenreEntity]
    func upsertGenres(_ genre: Genre) async throws
}

struct CoreDatalLocalDataSource: LocalDataSource {
    let coredataStack: CoreDataStack
    
    private func searchLocalMovies(query: String) async throws -> [MovieEntity] {
        let fetchRequest = NSFetchRequest<MovieEntity>(entityName: "Movie")
        fetchRequest.predicate = NSPredicate(format: "title CONTAINS[cd] %@", query)
        return try await coredataStack.fetch(fetchRequest)
    }
    
    func fetchLocalMovie(at page: Int, query: String, endpointType: EndpointType) async throws -> [MovieEntity] {
        let fetchRequest = NSFetchRequest<PageInfoEntity>(entityName: "PageInfo")
        fetchRequest.predicate = NSPredicate(
            format: "endpoint == %@ AND query == %@ AND pageNumber == %d",
            endpointType.rawValue,
            query,
            page
        )
        let result = try await coredataStack.fetch(fetchRequest).first?.movies as? Set<MovieEntity>
        return Array(result ?? [])
    }
    
    func fetchLocalMovie(by id: Int) async throws -> MovieEntity? {
        let fetchRequest: NSFetchRequest<MovieEntity> = MovieEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", id)
        return try await coredataStack.fetch(fetchRequest).first
    }
    
    func savePageInfo(page: Int, query: String, endpointType: EndpointType, movies: [Movie]) async throws {
        let context = try await coredataStack.getContext()
        let fetchRequest = NSFetchRequest<PageInfoEntity>(entityName: "PageInfo")
        fetchRequest.predicate = NSPredicate(
            format: "endpoint == %@ AND query == %@ AND pageNumber == %d",
            endpointType.rawValue,
            query,
            page
        )
        guard try await coredataStack.fetch(fetchRequest).first == nil else {
            return
        }
        try await context.perform {
            let pageInfo = PageInfoEntity(context: context)
            pageInfo.endpoint = endpointType.rawValue
            pageInfo.pageNumber = Int64(page)
            try movies.forEach { movie in
                let fetchRequest = NSFetchRequest<MovieEntity>(entityName: "Movie")
                fetchRequest.predicate = NSPredicate(format: "id == %d", movie.id)
                if let movie = try context.fetch(fetchRequest).first {
                    pageInfo.addToMovies(movie)
                }
            }
        }
        try await coredataStack.saveContext()
    }
    
    func upsertMovie(_ movie: Movie) async throws {
        let context = try await coredataStack.getContext()
        let fetchRequest = NSFetchRequest<MovieEntity>(entityName: "Movie")
        fetchRequest.predicate = NSPredicate(format: "id == %d", movie.id)
        let genres = try await fetchGenresByIds(movie.genresIds)
        await context.perform {
            let movieEntity = MovieEntity(context: context)
            movieEntity.id = Int64(movie.id)
            movieEntity.title = movie.title
            movieEntity.overview = movie.overview
            movieEntity.posterPath = movie.posterPath
            movieEntity.popularity = movie.popularity
            movieEntity.releaseDate = movie.releaseDate
            movieEntity.voteAverage = movie.voteAverage
            genres.forEach {
                movieEntity.addToGenres($0)
            }
        }
        try await coredataStack.saveContext()
    }
    
    private func fetchGenresByIds(_ ids: [Int]) async throws -> [GenreEntity] {
        let context = try await coredataStack.getContext()
        let fetchRequest = NSFetchRequest<GenreEntity>(entityName: "Genre")
        fetchRequest.predicate = NSPredicate(format: "id IN %@", ids)
        let result = try context.fetch(fetchRequest)
        return result
    }
    
    func upsertGenres(_ genre: Genre) async throws {
        let context = try await coredataStack.getContext()
        let fetchRequest = NSFetchRequest<GenreEntity>(entityName: "Genre")
        fetchRequest.predicate = NSPredicate(format: "id == %d", genre.id)
        try await context.perform {
            let genreEntity = try context.fetch(fetchRequest).first ?? GenreEntity(context: context)
            genreEntity.id = Int64(genre.id)
            genreEntity.title = genre.name
        }
        try await coredataStack.saveContext()
    }
    
    func fetchLocalGenres() async throws -> [GenreEntity] {
        let context = try await coredataStack.getContext()
        let fetchRequest = NSFetchRequest<GenreEntity>(entityName: "Genre")
        return try context.fetch(fetchRequest)
    }
}
