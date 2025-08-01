//
//  GenreRepositoryTests.swift
//  MovieFinder
//
//  Created by Ika on 01.08.2025.
//
import XCTest
@testable import MovieFinder

final class GenreRepositoryTests: XCTestCase {
    
    func testGetGenresCallsNetworkIfNotExistLocally() async throws {
        let (sut, spy) = makeSUT()
        spy.networking.expectedData = GenreResultDTO.mock()
        _ = try await sut.getGenres()
        XCTAssertEqual(1, spy.networking.numberOfMethodCall)
    }
    
    func testGetGenresReturnsGenresFromLocalDataSourceIfExist() async throws {
        let (sut, spy) = makeSUT()
        let expectedResult = await GenreEntity(genre: Genre.mock, context: spy.coreDataStack.getContext())
        spy.dataSource.expectedGenreEntities[Int(expectedResult.id)] = expectedResult
        let genres = try await sut.getGenres()
        XCTAssertEqual(expectedResult.title, genres[0].name)
    }
    
    func testGetGenresStoresGenresInLocalDataSource() async throws {
        let (sut, spy) = makeSUT()
        let expectedResult = GenreResultDTO.mock()
        spy.networking.expectedData = GenreResultDTO.mock()
        _ = try await sut.getGenres()
        XCTAssertEqual(spy.dataSource.expectedGenreEntities[Int(Genre.mock.id)]?.title, expectedResult.genres[0].name)
    }
    
    private func makeSUT() -> (DefaultGenreRepository, Spy) {
        let spy = Spy()
        return (DefaultGenreRepository(
            networking: spy.networking,
            localDataSource: spy.dataSource,
            apiResourcesConfig: APIResourcesConfigMock()
        ), spy)
    }
    
    private final class Spy {
        let coreDataStack = DefaultCoreDataStack(modelName: "db_model", inMemory: true)
        let networking = NetworkingSpy()
        lazy var dataSource = LocalDataSourceSpy(coreDataStack: coreDataStack)
    }
}
