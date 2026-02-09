//
//  Image+Extensions.swift
//  anywear
//
//  Image extensions for common operations
//

import SwiftUI

extension Image {
    init(uiImage: UIImage) {
        self.init(uiImage: uiImage)
    }

    func resize(to size: CGSize) -> some View {
        self
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size.width, height: size.height)
            .clipped()
    }

    func aspectFitted(to size: CGSize) -> some View {
        self
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size.width, height: size.height)
    }
}

extension UIImage {
    func withRoundedCorners(radius: CGFloat) -> UIImage? {
        let size = CGSize(width: radius * 2, height: radius * 2)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size),
                         cornerRadius: radius).addClip()
            self.draw(at: .zero)
        }
    }
}
