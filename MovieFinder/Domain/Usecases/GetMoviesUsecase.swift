//
//  GetMoviesUsecase.swift
//  MovieFinder
//
//  Created by Ika on 30.07.2025.
//

import Foundation

protocol GetMoviesUsecase {
    func execute(page: Int) async throws -> MovieResult
}

struct DefaultGetMoviesUsecase: GetMoviesUsecase {
    let movieRepository: MovieRepository
    let genreRepository: GenreRepository
    
    func execute(page: Int) async throws -> MovieResult {
        _ = try await genreRepository.getGenres()
        return try await movieRepository.getMovies(page: page)
    }
}
