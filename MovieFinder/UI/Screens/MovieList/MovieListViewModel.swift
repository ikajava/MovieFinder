//
//  MovieListViewModel.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

protocol MovieListViewModelDependencies {
    func makeGetMoviesUsecase() -> GetMoviesUsecase
    func makeAPIResourcesConfig() -> APIResourcesConfig
}

final class MovieListViewModel: ObservableObject {
    
    private let usecase: GetMoviesUsecase
    private let resourcesConfig: APIResourcesConfig
    private var isLoading = false
    private var currentPage = 0
    private var totalPages = 1
    private var fetchedMovies: [Movie] = []
    
    @Published var screenState: ScreenState<[MovieListViewData]> = .loading
    
    
    init(dependencies: MovieListViewModelDependencies) {
        self.usecase = dependencies.makeGetMoviesUsecase()
        self.resourcesConfig = dependencies.makeAPIResourcesConfig()
    }
    
    @MainActor
    func onLoad() async {
        guard isLoading == false, currentPage < totalPages else { return }
        isLoading = true
        do {
            currentPage += 1
            let movieResult = try await usecase.execute(page: currentPage)
            isLoading = false
            currentPage = movieResult.page
            totalPages = movieResult.totalPages
            fetchedMovies.append(contentsOf: movieResult.movies)
            screenState = .loaded(fetchedMovies.map({ makeData($0) }))
        } catch {
            screenState = .error(error.localizedDescription)
        }
    }
    
    
    private func makeData(_ movie: Movie) -> MovieListViewData {
        return MovieListViewData(
            id: movie.id,
            title: movie.title,
            year: formatDate(dateString: movie.releaseDate),
            rating: "Rating: \(String(format: "%.1f", movie.voteAverage))",
            posterURLString: resourcesConfig.resourcesURL + movie.posterPath
        )
    }
    
    private func formatDate(dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }
        let outputFormatter = DateFormatter()
        outputFormatter.dateStyle = .medium
        return outputFormatter.string(from: date)
    }
}
