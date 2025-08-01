//
//  MovieListViewModel.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI
import Combine

protocol MovieListViewModelDependencies {
    func makeGetMoviesUsecase() -> GetMoviesUsecase
    func makeSearchMoviesUsecase() -> SearchMoviesUsecase
    func makeAPIResourcesConfig() -> APIResourcesConfig
}

final class MovieListViewModel: ObservableObject {
    
    private let getMoviesUsecase: GetMoviesUsecase
    private let searchMoviesUseCase: SearchMoviesUsecase
    private let resourcesConfig: APIResourcesConfig
    private var isLoading = false
    private var currentPage = 0
    private var currentSearchPage = 0
    private var totalPages = 1
    private var totalSearchPages = 1
    private var fetchedMovies: [Movie] = []
    private var cancellables: Set<AnyCancellable> = []
    
    @Published var screenState: ScreenState<[MovieListViewData]> = .loading
    @Published var searchText: String = ""
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    
    init(dependencies: MovieListViewModelDependencies) {
        self.getMoviesUsecase = dependencies.makeGetMoviesUsecase()
        self.searchMoviesUseCase = dependencies.makeSearchMoviesUsecase()
        self.resourcesConfig = dependencies.makeAPIResourcesConfig()
        setupObservers()
    }
    
    private func setupObservers() {
        $searchText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] updateText in
                guard let self else { return }
                guard updateText.isEmpty == false else {
                    self.screenState = .loaded(self.fetchedMovies.map({ self.makeData($0) }))
                    return
                }
                Task {
                    await self.searchMovies(query: updateText)
                }
            }
            .store(in: &cancellables)
    }
    
    @MainActor
    private func searchMovies(query: String) async {
        guard isLoading == false else { return }
        do {
            isLoading = true
            currentSearchPage += 1
            let movieResult = try await searchMoviesUseCase
                .execute(query: query, page: currentSearchPage)
            isLoading = false
            currentSearchPage = movieResult.page
            totalSearchPages = movieResult.totalPages
            screenState = .loaded(
                movieResult
                    .movies.map({ makeData($0) })
            )
        } catch let error as APIError {
            if case .networkingFailure = error {
                isLoading = false
                return
            } else {
                displayError(message: error.localizedDescription)
            }
        } catch {
            displayError(message: error.localizedDescription)
        }
    }
    
    private func displayError(message: String) {
        isLoading = false
        showAlert = true
        alertMessage = message
    }
    
    @MainActor
    func loadMovies() async {
        if searchText.isEmpty == false {
            await searchMovies(query: searchText)
        } else {
            await listMovies()
        }
    }
    
    @MainActor
    func listMovies() async {
        guard isLoading == false, currentPage < totalPages else { return }
        isLoading = true
        do {
            currentPage += 1
            let movieResult = try await getMoviesUsecase.execute(page: currentPage)
            isLoading = false
            currentPage = movieResult.page
            totalPages = movieResult.totalPages
            fetchedMovies.append(contentsOf: movieResult.movies)
            screenState = .loaded(fetchedMovies.map({ makeData($0) }))
        } catch {
            isLoading = false
            showAlert = true
            alertMessage = error.localizedDescription
        }
    }
    
    
    private func makeData(_ movie: Movie) -> MovieListViewData {
        return MovieListViewData(
            id: movie.id,
            title: movie.title,
            year: CustomDateFormatter.formatDate(dateString: movie.releaseDate),
            rating: "Rating: \(String(format: "%.1f", movie.voteAverage))",
            posterURLString: resourcesConfig.resourcesURL + movie.posterPath
        )
    }
}
