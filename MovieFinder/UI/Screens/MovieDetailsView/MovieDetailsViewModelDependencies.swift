//
//  MovieDetailsViewModelDependencies.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import SwiftUI

protocol MovieDetailsViewModelDependencies {
    func makeGetGenresUseCase() -> GetGenresUsecase
    func makeGetMovieByIDUsecase() -> GetMovieByIDUsecase
    func makeAPIResourcesConfig() -> APIResourcesConfig
}

final class MovieDetailsViewModel: ObservableObject {
    private let getGenresUsecase: GetGenresUsecase
    private let getMovieByIdUsecase: GetMovieByIDUsecase
    private let apiResourcesConfig: APIResourcesConfig
    private let movieId: Int
    
    @Published var screenState: ScreenState<MoviewDetailsViewData> = .loading
    
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    init(movieId: Int, dependencies: MovieDetailsViewModelDependencies) {
        self.movieId = movieId
        self.getGenresUsecase = dependencies.makeGetGenresUseCase()
        self.getMovieByIdUsecase = dependencies.makeGetMovieByIDUsecase()
        self.apiResourcesConfig = dependencies.makeAPIResourcesConfig()
    }
    
    @MainActor
    func onLoad() async {
        do {
            guard let movie = try await getMovieByIdUsecase.execute(id: movieId) else {
                showAlert = true
                alertMessage = "Movie not found!"
                return
            }
            let genres = try await getGenresUsecase.execute(for: movie.genresIds)
            let viewData = MoviewDetailsViewData(
                title: movie.title,
                rating: "Rating: \(String(format: "%.1f", movie.voteAverage))",
                releaseDate: CustomDateFormatter.formatDate(dateString: movie.releaseDate),
                posterURLPath: apiResourcesConfig.resourcesURL + movie.posterPath,
                genres: genres.map({ $0.name })
            )
            screenState = .loaded(viewData)
        } catch {
            showAlert = true
            alertMessage = error.localizedDescription
        }
    }
}

extension DIContainer: MovieDetailsViewModelDependencies {
    func makeGetMovieByIDUsecase() -> GetMovieByIDUsecase {
        DefaultGetMovieByIDUsecase(repository: makeMovieRepository())
    }
    
    func makeGetGenresRepository() -> GenreRepository {
        return DefaultGenreRepository(
            networking: makeNetworking(),
            localDataSource: makeLocalDataSource(),
            apiResourcesConfig: makeAPIResourcesConfig()
        )
    }
    
    func makeGetGenresUseCase() -> GetGenresUsecase {
        DefaultGetGenresUsecase(repository: makeGetGenresRepository())
    }
    
    func makeMovieDetailsViewModel(movieId: Int) -> MovieDetailsViewModel {
        return MovieDetailsViewModel(movieId: movieId, dependencies: self)
    }
}
