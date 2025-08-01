//
//  Movie.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
struct MovieResult {
    let page: Int
    let totalPages: Int
    let movies: [Movie]
}

struct Movie: Hashable {
    let id: Int
    let overview: String
    let popularity: Double
    let posterPath: String
    let releaseDate: String
    let voteAverage: Double
    let title: String
    let genresIds: [Int]
}
