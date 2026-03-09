//
//  BottomDrawer.swift
//  LMSApp
//
//  Created by Ishika Thakur on 01/03/26.
//

import SwiftUI
import Foundation

struct BottomDrawerView<Content: View>: View {
    @Binding var isPresented: Bool
    let heading: String
    let description: String?
    let whiteButtonTitle: String
    let blueButtonTitle: String
    let onWhiteTap: () -> Void
    let onBlueTap: () -> Void
    @ViewBuilder var content: () -> Content

    init(
        isPresented: Binding<Bool>,
        heading: String,
        description: String? = nil,
        whiteButtonTitle: String,
        blueButtonTitle: String,
        onWhiteTap: @escaping () -> Void,
        onBlueTap: @escaping () -> Void
    ) where Content == EmptyView {
        _isPresented = isPresented
        self.heading = heading
        self.description = description
        self.whiteButtonTitle = whiteButtonTitle
        self.blueButtonTitle = blueButtonTitle
        self.onWhiteTap = onWhiteTap
        self.onBlueTap = onBlueTap
        self.content = { EmptyView() }
    }

    init(
        isPresented: Binding<Bool>,
        heading: String,
        description: String? = nil,
        whiteButtonTitle: String,
        blueButtonTitle: String,
        onWhiteTap: @escaping () -> Void,
        onBlueTap: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        _isPresented = isPresented
        self.heading = heading
        self.description = description
        self.whiteButtonTitle = whiteButtonTitle
        self.blueButtonTitle = blueButtonTitle
        self.onWhiteTap = onWhiteTap
        self.onBlueTap = onBlueTap
        self.content = content
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture { isPresented = false }

            VStack(alignment: .leading, spacing: 16) {
                Text(heading)
                    .font(.headline)

                if let desc = description, !desc.isEmpty {
                    Text(desc)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.top, 16)
                }
                

                content()

                HStack(spacing: 12) {
                    Button(action: onWhiteTap) {
                        Text(whiteButtonTitle)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.blue.opacity(0.5), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Button(action: onBlueTap) {
                        Text(blueButtonTitle)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 16)
                .padding(.top, 16)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(16)

        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    BottomDrawerView(isPresented: .constant(true), heading: "Are you sure you want to Exit?", description: "", whiteButtonTitle: "No", blueButtonTitle: "Yes", onWhiteTap: {}, onBlueTap: {})
}
