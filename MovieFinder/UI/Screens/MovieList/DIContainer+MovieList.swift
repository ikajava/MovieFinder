//
//  DIContainer+MovieList.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//

extension DIContainer: MovieListViewModelDependencies {
    func makeSearchMoviesUsecase() -> SearchMoviesUsecase {
        let repository = makeMovieRepository()
        return DefaultSearchMoviesUsecase(repository: repository)
    }
    
    func makeMovieListViewModel() -> MovieListViewModel {
        MovieListViewModel(dependencies: self)
    }
    
    func makeGetMoviesUsecase() -> GetMoviesUsecase {
        return DefaultGetMoviesUsecase(
            movieRepository: makeMovieRepository(),
            genreRepository: makeGetGenresRepository()
        )
    }
    
    func makeAPIResourcesConfig() -> APIResourcesConfig {
        return DefaultAPIResourcesConfig()
    }
    
    func makeLocalDataSource() -> LocalDataSource {
        return CoreDatalLocalDataSource(coredataStack: makeCoreDataStack())
    }
}
