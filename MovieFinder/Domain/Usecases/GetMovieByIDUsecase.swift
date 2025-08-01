//
//  GetMovieByIDUsecase.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//

protocol GetMovieByIDUsecase {
    func execute(id: Int) async throws -> Movie?
}

struct DefaultGetMovieByIDUsecase: GetMovieByIDUsecase {
    let repository: MovieRepository
    
    func execute(id: Int) async throws -> Movie? {
        try await repository.getMovie(by: id)
    }
}
