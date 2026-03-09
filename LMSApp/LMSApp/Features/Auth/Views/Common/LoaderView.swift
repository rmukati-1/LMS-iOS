//
//  LoaderView.swift
//  LMSApp
//
//  Created by Ishika Thakur on 01/03/26.
//

import Foundation
import SwiftUI

struct ArcLoader: View {
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .frame(width: 108, height: 108)
                .overlay {
                    VStack(spacing: 6) {
                        Circle()
                            .trim(from: 0, to: 0.66)
                            .stroke(Color.blue, lineWidth: 3)
                            .frame(width: 48, height: 48)
                            .rotationEffect(.degrees(isAnimating ? 360 : 0))
                            .animation(
                                .linear(duration: 0.8)
                                .repeatForever(autoreverses: false),
                                value: isAnimating
                            )

                        Text("Loading...")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { isAnimating = true }
    }
}

#Preview {
    ArcLoader()
}
