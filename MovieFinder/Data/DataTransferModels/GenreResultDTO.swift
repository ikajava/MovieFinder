//
//  GenreResultDTO.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//

struct GenreResultDTO: Decodable {
    let genres: [GenreDTO]
}

struct GenreDTO: Decodable {
    let id: Int
    let name: String
}
