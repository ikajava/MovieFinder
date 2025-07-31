//
//  MovieListView.swift
//  MovieFinder
//
//  Created by Ika on 29.07.2025.
//
import SwiftUI

struct MovieListView: View {
    @Environment(\.router) private var router
    @StateObject private var viewModel: MovieListViewModel
    
    init(diContainer: DIContainer) {
        _viewModel = StateObject(wrappedValue: diContainer.makeMovieListViewModel())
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
            Text("Loading...")
        case .loaded(let movies):
            List(movies.indices, id: \.self) { movieIdx in
                MovieCell(viewData: movies[movieIdx]) {
                    router.push(.movieDetails(id: movies[movieIdx].id))
                }.task {
                    if movieIdx == movies.count - 1 {
                        await viewModel.onLoad()
                    }
                }
            }.listStyle(.plain)
        case .error(let error):
            Text("Error: \(error)")
        }
    }
}

private struct MovieCell: View {
    let viewData: MovieListViewData
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                AsyncImage(
                    url: URL(string: viewData.posterURLString), content: { image in
                        image
                            .resizable()
                            .scaledToFit()
                    }, placeholder: {
                        Image(systemName: "photo")
                    }
                )
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewData.title)
                        .font(.title3)
                    Text(viewData.year)
                        .font(.subheadline)
                }
                Spacer()
                HStack(spacing: 8) {
                    Text(viewData.rating)
                    Image(systemName: "chevron.right")
                }
            }.frame(height: 60)
        }
    }
}

#Preview {
    MovieCell(
        viewData: .stub,
        onTap: {}
    )
}
