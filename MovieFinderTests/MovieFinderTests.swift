//
//  MovieFinderTests.swift
//  MovieFinderTests
//
//  Created by Ika on 28.07.2025.
//

import XCTest
@testable import MovieFinder

final class MovieRepositoryTests: XCTestCase {
    
    func testMovieFetchSuccessfulIfExistLocally() async throws {
        let (sut, spy) = makeSUT()
        let expectation = await MovieEntity(movie: Movie.mock(id: 1), context: spy.coreDataStack.getContext())
        spy.dataSource.expectedMovieEntities[Int(expectation.id)] = expectation
        let movie = try await sut.getMovie(by: Int(expectation.id))
        XCTAssertEqual(1, movie?.id)
    }
    
    func testMovieFetchFailedIfNotExistLocally() async throws {
        let (sut, _) = makeSUT()
        let movie = try await sut.getMovie(by: 1)
        XCTAssertNil(movie)
    }
    
    func testGetMoviesCallsNetworkIfLocalIsEmpty() async throws {
        let (sut, spy) = makeSUT()
        XCTAssertEqual(spy.networking.numberOfMethodCall, 0)
        spy.networking.expectedData = MovieResultDTO.mock()
        _ = try await sut.getMovies()
        XCTAssertEqual(spy.networking.numberOfMethodCall, 1)
    }
    
    func testGetMoviesRetursLocalDataIfAvailable() async throws {
        let (sut, spy) = makeSUT()
        spy.dataSource.expectedMovieEntities[1] = await MovieEntity(movie: Movie.mock(id: 1), context: spy.coreDataStack.getContext())
        let _ = try await sut.getMovies()
        XCTAssertEqual(spy.networking.numberOfMethodCall, 0)
    }
    
    func testGetMoviesStoresRemoteMoviesLocally() async throws {
        let (sut, spy) = makeSUT()
        let expectation = MovieResultDTO.mock()
        spy.networking.expectedData = expectation
        _ = try await sut.getMovies()
        XCTAssertEqual(spy.dataSource.expectedMovieEntities.count, 1)
        XCTAssertEqual(spy.dataSource.expectedMovieEntities[1]?.title, expectation.results[0].title)
    }
    
    func testSearchMoviesCallsNetworkIfLocalIsEmpty() async throws {
        let (sut, spy) = makeSUT()
        XCTAssertEqual(spy.networking.numberOfMethodCall, 0)
        spy.networking.expectedData = MovieResultDTO.mock()
        _ = try await sut.searchMovies(query: "")
        XCTAssertEqual(spy.networking.numberOfMethodCall, 1)
    }
    
    func testSearchMoviesStoresRemoteMoviesLocally() async throws {
        let (sut, spy) = makeSUT()
        let expectation = MovieResultDTO.mock()
        spy.networking.expectedData = expectation
        _ = try await sut.searchMovies(query: "")
        XCTAssertEqual(spy.dataSource.expectedMovieEntities.count, 1)
        XCTAssertEqual(spy.dataSource.expectedMovieEntities[1]?.title, expectation.results[0].title)
    }

    private func makeSUT() -> (DefaultMovieRepository, Spy) {
        let spy = Spy()
        return (DefaultMovieRepository(
            networking: spy.networking,
            apiResourcesConfig: APIResourcesConfigMock(),
            localDataSource: spy.dataSource,
            userDefaults: UserDefaults()
        ), spy)
    }
    
    private final class Spy {
        let coreDataStack = DefaultCoreDataStack(modelName: "db_model", inMemory: true)
        let networking = NetworkingSpy()
        lazy var dataSource = LocalDataSourceSpy(coreDataStack: coreDataStack)
    }
}
