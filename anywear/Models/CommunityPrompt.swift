//
//  CommunityPrompt.swift
//  anywear
//
//  Data model for community-shared prompts in the Nanobanana system
//

import Foundation

struct CommunityPrompt: Identifiable, Codable, Hashable {
    let id = UUID()
    let text: String
    let author: String
    var likes: Int
    var comments: [Comment]
    let createdAt: Date
    let tags: [String]
    let category: String

    struct Comment: Codable, Hashable {
        let id = UUID()
        let author: String
        let text: String
        let createdAt: Date
    }

    init(
        text: String,
        author: String,
        likes: Int = 0,
        comments: [Comment] = [],
        createdAt: Date = Date(),
        tags: [String] = [],
        category: String = "General"
    ) {
        self.text = text
        self.author = author
        self.likes = likes
        self.comments = comments
        self.createdAt = createdAt
        self.tags = tags
        self.category = category
    }

    mutating func addComment(_ comment: Comment) {
        comments.append(comment)
    }

    var categoryName: String {
        category
    }

    mutating func addLike() {
        likes += 1
    }
}