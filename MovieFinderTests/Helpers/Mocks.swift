//
//  Mocks.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//
import XCTest
import CoreData
@testable import MovieFinder

extension MovieEntity {
    convenience init(movie: Movie, context: NSManagedObjectContext) async {
        self.init(context: context)
        self.id = Int64(movie.id)
        self.title = movie.title
        self.overview = movie.overview
        self.voteAverage = movie.voteAverage
        self.releaseDate = movie.releaseDate
        self.posterPath = movie.posterPath
        for genreId in movie.genresIds {
            let genre = await GenreEntity(genre: .init(id: genreId, name: "genre"), context: context)
            self.addToGenres(genre)
        }
    }
}

extension GenreEntity {
    convenience init(genre: Genre, context: NSManagedObjectContext) async {
        self.init(context: context)
        self.id = Int64(genre.id)
        self.title = genre.name
    }
}

extension Movie {
    static func mock(id: Int = 1) -> Self {
        return Movie(
            id: id,
            overview: "overview",
            popularity: 0.0,
            posterPath: "posterPath",
            releaseDate: "2020-01-01",
            voteAverage: 0.0,
            title: "title",
            genresIds: [1,2,3]
        )
    }
}

extension Genre {
    static var mock: Genre {
        return Genre(id: 1, name: "custom genre")
    }
}

extension MovieDTO {
    static func mock(id: Int = 1) -> Self {
        return MovieDTO(
            id: id,
            overview: "overview",
            popularity: 0.0,
            posterPath: "posterPath",
            releaseDate: "2020-01-01",
            voteAverage: 0.0,
            title: "title",
            genreIds: [1,2,3]
        )
    }
}

extension MovieResultDTO {
    static func mock(id: Int = 1) -> Self {
        return MovieResultDTO(
            page: 1,
            results: [MovieDTO.mock(id: id)],
            totalPages: 1,
            totalResults: 1
        )
    }
}

extension GenreResultDTO {
    static func mock(id: Int = 1) -> Self {
        return GenreResultDTO(
            genres: [GenreDTO(id: id, name: "genre")]
        )
    }
}
