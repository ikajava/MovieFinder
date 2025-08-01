//
//  LocalDataSourceSpy.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//
import XCTest
@testable import MovieFinder

final class LocalDataSourceSpy: LocalDataSource {
    var expectedMovieEntities: [Int: MovieEntity] = [:]
    var expectedGenreEntities: [Int: GenreEntity] = [:]
    let coreDataStack: CoreDataStack
    
    init(coreDataStack: CoreDataStack) {
        self.coreDataStack = coreDataStack
    }
    
    func fetchLocalMovie(by id: Int) async throws -> MovieEntity? {
        return expectedMovieEntities.first?.value
    }
    
    func fetchLocalMovie(at page: Int, query: String, endpointType: MovieFinder.EndpointType) async throws -> [MovieEntity] {
        return expectedMovieEntities.values.map(\.self)
    }
    
    func savePageInfo(page: Int, query: String, endpointType: EndpointType, movies: [Movie]) async throws {
        
    }
    
    func upsertMovie(_ movie: Movie) async throws {
        expectedMovieEntities[movie.id] = await MovieEntity(movie: movie, context: try await coreDataStack.getContext())
    }
    
    func fetchLocalGenres() async throws -> [GenreEntity] {
        expectedGenreEntities.values.map( \.self )
    }
    
    func upsertGenres(_ genre: Genre) async throws {
        expectedGenreEntities[genre.id] = await GenreEntity(genre: genre, context: try await coreDataStack.getContext())
    }
}
