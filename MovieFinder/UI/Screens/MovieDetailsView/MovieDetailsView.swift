//
//  MovieDetailsView.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

struct MoviewDetailsViewData {
    let title: String
    let rating: String
    let releaseDate: String
    let posterURLPath: String
    let genres: [String]
}

struct MovieDetailsView: View {
    
    @StateObject var viewModel: MovieDetailsViewModel
    
    init(diContainer: DIContainer, movieId: Int) {
        _viewModel = StateObject(wrappedValue: diContainer.makeMovieDetailsViewModel(movieId: movieId))
    }
    
    var body: some View {
        content()
            .task {
                await viewModel.onLoad()
            }
    }
    
    @ViewBuilder
    func content() -> some View {
        switch viewModel.screenState {
        case .loading:
            VStack {
                ProgressView()
                Text("Loading...")
            }
        case .loaded(let data):
            VStack(alignment: .center, spacing: 8) {
                AsyncImage(
                    url: URL(string: data.posterURLPath), content: { image in
                        image
                            .resizable()
                            .scaledToFit()
                    }, placeholder: {
                        Image(systemName: "photo")
                    }
                )
                Text(data.title)
                    .font(.title2)
                Text(data.releaseDate)
                    .font(.title3)
                Text(data.rating)
                    .font(.title3)
                List(data.genres, id: \.self) { genre in
                    Text(genre)
                }.listStyle(.plain)
            }
        }
    }
}
