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
    let repository: MovieListRepository
    
    func execute(page: Int) async throws -> MovieResult {
        try await repository.getMovies(page: page)
    }
}
