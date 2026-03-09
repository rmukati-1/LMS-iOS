//
//  APIErrorBanner.swift
//  LMSApp
//
//  Created by Ishika Thakur on 09/03/26.
//


import Foundation
struct APIErrorBanner {
    func mapToBanner(_ error: Error) -> (BannerPayload) {

        // NETWORK (no internet, timeout, etc.) -> networkError banner
        if let urlErr = error as? URLError {
            switch urlErr.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return (BannerPayload(type: .networkError,
                                      title: "No internet connection",
                                      subtitle: "Please check your network.",
                                      autoDismissSeconds: nil))
            case .timedOut:
                return (BannerPayload(type: .networkError,
                                      title: "Network timeout",
                                      subtitle: "Please try again.",
                                      autoDismissSeconds: 4))
            default:
                return (BannerPayload(type: .networkError,
                                      title: "Network error",
                                      subtitle: urlErr.localizedDescription,
                                      autoDismissSeconds: 4))
            }
        }

        // BACKEND API ERROR (has status + code)
        if let api = error as? APIError {
            let status = api.statusCode ?? 0
            let code = api.code ?? ""

            // 5xx -> serverError banner
            if (500...599).contains(status) {
                return (BannerPayload(type: .serverError,
                                      title: "Server is currently unreachable",
                                      subtitle: "Try again later (\(status)).",
                                      autoDismissSeconds: nil))
            }

            // Explicit backend codes you already send
            switch code {

            // OTP flow
            case "OTP_RATE_LIMITED":
                return (BannerPayload(type: .error,
                                      title: "Too many OTP requests",
                                      subtitle: "Please try again later.",
                                      autoDismissSeconds: 4))

            case "OTP_EXPIRED":
                return (BannerPayload(type: .error,
                                      title: "OTP expired",
                                      subtitle: "Please resend OTP.",
                                      autoDismissSeconds: 4))

            case "OTP_INVALID":
                return (BannerPayload(type: .error,
                                      title: "Invalid OTP",
                                      subtitle: "Please check and try again.",
                                      autoDismissSeconds: 4))

            // Reset password
            case "RESET_TOKEN_EXPIRED":
                return (BannerPayload(type: .error,
                                      title: "Session timed out",
                                      subtitle: "Please try again from the beginning.",
                                      autoDismissSeconds: 4))

            // Auth / tokens
            case "INVALID_CREDENTIALS":
                return (BannerPayload(type: .error,
                                      title: "Invalid credentials",
                                      subtitle: "Please try again.",
                                      autoDismissSeconds: 4))

            case "TOKEN_EXPIRED", "TOKEN_INVALID":
                // For protected APIs later (interceptor)
                return (BannerPayload(type: .error,
                                      title: "Session expired",
                                      subtitle: "Please sign in again.",
                                      autoDismissSeconds: 4))

            case "REFRESH_TOKEN_EXPIRED", "REFRESH_TOKEN_INVALID":
                return (BannerPayload(type: .error,
                                      title: "Session expired",
                                      subtitle: "Please sign in again.",
                                      autoDismissSeconds: 4))
                
            case "ALREADY_EXISTS":
                return (BannerPayload(type: .error,
                                      title: "Email Already Exists",
                                      subtitle: "Please try with another email",
                                      autoDismissSeconds: 4))

            // Validation / general
            case "VALIDATION_FAILED":
                return (BannerPayload(type: .error,
                                      title: api.message ?? "Validation failed",
                                      subtitle: nil,
                                      autoDismissSeconds: 4))

            default:
                // Any other 4xx -> error banner using backend message
                return (BannerPayload(type: .error,
                                      title: api.message ?? "Something went wrong",
                                      subtitle: nil,
                                      autoDismissSeconds: 4))
            }
        }

        // Fallback
        return (BannerPayload(type: .error,
                              title: "Something went wrong",
                              subtitle: error.localizedDescription,
                              autoDismissSeconds: 4))
    }
}
