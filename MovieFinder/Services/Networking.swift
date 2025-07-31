//
//  Networking.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import Foundation

protocol Networking {
    func data<T: Decodable>(from endpoint: Endpoint) async throws -> T
}

struct DefaultNetworking: Networking {
    private let successCodes: Range<Int> = 200..<300
    
    let urlSession: URLSession
    
    func data<T: Decodable>(from endpoint: Endpoint) async throws -> T {
        guard
            let data = try? await urlSession.data(from: endpoint.makeURL()),
            let statusCode = (data.1 as? HTTPURLResponse)?.statusCode
        else {
            throw APIError.unexpectedError
        }
        guard successCodes.contains(statusCode) else {
            throw APIError.httpError(statusCode: statusCode)
        }
        
        let decoded = try JSONDecoder().decode(T.self, from: data.0)
        return decoded
    }
}
