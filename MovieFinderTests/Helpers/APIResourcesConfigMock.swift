//
//  APIResourcesConfigMock.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//
import XCTest
@testable import MovieFinder

final class APIResourcesConfigMock: APIResourcesConfig {
    var resourcesURL: String = "resourcesString"
    var apiURL: String = "apiURLString"
    var apiKey: String = "apiKeyString"
}
