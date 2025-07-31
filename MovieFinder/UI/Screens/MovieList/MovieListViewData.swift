//
//  MovieListViewData.swift
//  MovieFinder
//
//  Created by Ika on 30.07.2025.
//

struct MovieListViewData: Identifiable, Hashable {
    let id: Int
    let title: String
    let year: String
    let rating: String
    let posterURLString: String
}


#if DEBUG
extension MovieListViewData {
    static var stub: Self {
        MovieListViewData(
            id: (1..<10).randomElement() ?? 0,
            title: "Stub moview title",
            year: "11 Jul 2025",
            rating: "8.9",
            posterURLString: "https://image.tmdb.org/t/p/w500/9OJrJypP0uKUdJmPXSWnahCUdAx.jpg"
        )
    }
}
#endif
