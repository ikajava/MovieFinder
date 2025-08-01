//
//  SearchMoviesUsecase.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
protocol SearchMoviesUsecase {
    func execute(query: String, page: Int) async throws -> MovieResult
}

struct DefaultSearchMoviesUsecase: SearchMoviesUsecase {
    let repository: MovieRepository
    
    func execute(query: String, page: Int) async throws -> MovieResult {
        try await repository.searchMovies(query: query, page: page)
    }
    
}
