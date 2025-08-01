//
//  GetGenresUsecase.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//

import Foundation

protocol GetGenresUsecase {
    func execute(for ids: [Int]) async throws -> [Genre]
}

struct DefaultGetGenresUsecase: GetGenresUsecase {
    let repository: GenreRepository
    
    func execute(for ids: [Int]) async throws -> [Genre] {
        return try await repository.getGenres(by: ids)
    }
}
