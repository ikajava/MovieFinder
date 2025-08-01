//
//  Endpoint.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import struct Foundation.URL

protocol Endpoint {
    func makeURL() throws -> URL
}
