//
//  APIError.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//

enum APIError: Error {
    case unexpectedError
    case httpError(statusCode: Int)
    case encodingFailure
    case networkingFailure
}
