//
//  CustomDateFormatter.swift
//  MovieFinder
//
//  Created by Ika on 31.07.2025.
//
import Foundation

struct CustomDateFormatter {
    static func formatDate(dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        inputFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }
        let outputFormatter = DateFormatter()
        outputFormatter.dateStyle = .long
        return outputFormatter.string(from: date)
    }
}
