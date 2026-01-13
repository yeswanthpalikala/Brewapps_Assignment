//
//  Quote.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import Foundation

struct Quote: Identifiable, Codable {
    let id: UUID
    let content: String
    let author: String
    let category: String?
}
