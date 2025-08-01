//
//  NetworkingSpy.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//


import XCTest
@testable import MovieFinder
final class NetworkingSpy: Networking {
    struct NoDataError: Error {}
    var numberOfMethodCall: Int = 0
    var expectedData: Decodable?
    
    func data<T: Decodable>(from endpoint: Endpoint) async throws -> T {
        numberOfMethodCall += 1
        if let expectedData = expectedData as? T {
            return expectedData
        } else {
            throw NoDataError()
        }
    }
}
