//
//  BannerView.swift
//  LMSApp
//
//  Created by Ishika Thakur on 09/03/26.
//

import Foundation

import SwiftUI

enum BannerType {
    case success
    case error
    case serverError
    case networkError

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "exclamationmark.circle.fill"
        case .serverError: return "icloud.slash"
        case .networkError: return "wifi.slash"
        }
    }

    var background: Color {
        switch self {
        case .success: return Color(red: 0.90, green: 0.98, blue: 0.93)
        case .error: return Color(red: 1.00, green: 0.93, blue: 0.93)
        case .serverError: return Color(red: 0.45, green: 0.10, blue: 0.12) // maroon
        case .networkError: return Color(red: 1.00, green: 0.97, blue: 0.88) // light yellow
        }
    }

    var border: Color {
        switch self {
        case .success: return Color(red: 0.70, green: 0.92, blue: 0.78)
        case .error: return Color(red: 0.96, green: 0.74, blue: 0.74)
        case .serverError: return Color.clear
        case .networkError: return Color(red: 0.96, green: 0.86, blue: 0.55)
        }
    }

    var iconColor: Color {
        switch self {
        case .success: return Color(red: 0.14, green: 0.60, blue: 0.35)
        case .error: return Color(red: 0.72, green: 0.16, blue: 0.18)
        case .serverError: return .white
        case .networkError: return Color(red: 0.72, green: 0.33, blue: 0.05)
        }
    }

    var titleColor: Color {
        switch self {
        case .serverError: return .white
        default: return .primary
        }
    }

    var subtitleColor: Color {
        switch self {
        case .serverError: return .white.opacity(0.9)
        default: return .secondary
        }
    }

    var closeColor: Color {
        switch self {
        case .serverError: return .white.opacity(0.9)
        default: return .secondary
        }
    }
}

struct BannerPayload: Equatable {
    var type: BannerType
    var title: String
    var subtitle: String?
    var autoDismissSeconds: Double?
}

struct BannerView: View {
    let type: BannerType
    let title: String
    var subtitle: String? = nil
    var autoDismissSeconds: Double? = nil
    let onDismiss: () -> Void

    @State private var dismissTask: Task<Void, Never>?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(type.iconColor)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(type.titleColor)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(type.subtitleColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                dismissTask?.cancel()
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(type.closeColor)
                    .padding(.leading, 6)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(type.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(type.border, lineWidth: type.border == .clear ? 0 : 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
        .onAppear {
            guard let seconds = autoDismissSeconds, seconds > 0 else { return }
            dismissTask?.cancel()
            dismissTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                if !Task.isCancelled { onDismiss() }
            }
        }
        .onDisappear { dismissTask?.cancel() }
    }
}

#Preview {
    BannerView(type: .serverError, title: "Success", subtitle: "Double Success", autoDismissSeconds: 3, onDismiss: {})
}
