//
//  DIContainer+MovieList.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//

extension DIContainer: MovieListViewModelDependencies {
    func makeMovieListViewModel() -> MovieListViewModel {
        MovieListViewModel(dependencies: self)
    }
    
    func makeGetMoviesUsecase() -> GetMoviesUsecase {
        let repository = makeMovieListRepository()
        return DefaultGetMoviesUsecase(repository: repository)
    }
    
    func makeAPIResourcesConfig() -> APIResourcesConfig {
        return DefaultAPIResourcesConfig()
    }
}
