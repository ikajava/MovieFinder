//
//  ScreenState.swift
//  MovieFinder
//
//  Created by Ika on 30.07.2025.
//

enum ScreenState<T> {
    case loading
    case loaded(T)
    case error(String)
}
