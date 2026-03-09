## EduTrack AI – iOS App (SwiftUI)

### Overview

This is the iOS client for EduTrack AI. It currently includes:

- Auth flow: Login, Register, Forgot Password, Verify OTP, Reset Password
- SwiftUI MVVM architecture
- Networking with `URLSession` + async/await
- Secure token storage in Keychain
- Global banners for success, validation, server, and network errors
- Optional OTP resend with 2-minute cooldown

---

### 1. Prerequisites

- **macOS** with Xcode 15+ installed
- **Swift 5.9+**
- Backend running locally at `http://localhost:8080`
  - If testing on a physical device, use your Mac’s LAN IP or a tunnel (e.g. ngrok)

---

### 2. Project structure

Root: `LMS-iOS/LMSApp`

Key folders:

- `Core/Network/`
  - `APIConfig.swift` – base URL configuration
  - `APIClient.swift` – generic networking client
  - `APIError.swift` – error model
  - `AuthAPI.swift` – calls auth endpoints
- `Core/Storage/`
  - `KeychainManager.swift` – stores access/refresh tokens
- `Core/Errors/`
  - `APIErrorMapper.swift` – maps API errors → banner + navigation behavior
- `Features/Auth/`
  - `ViewModels/` – `LoginViewModel`, `RegistrationViewModel`, `VerifyOTPViewModel`, `ResetPasswordViewModel`, etc.
  - `Views/` – SwiftUI screens for login, register, forgot password, verify OTP, reset password
  - `AuthCoordinator` / `AuthFlowView` – drives navigation for auth
- `Shared/`
  - `FigmaBannerView.swift` – reusable banner component
  - `Loader` views – small centered loaders
  - `BottomDrawerView.swift` – reusable bottom drawer

---

### 3. Configure backend URL

Edit `Core/Network/APIConfig.swift`:

```swift
enum APIConfig {
    // For simulator talking to backend on same Mac
    static let baseURL = "http://localhost:8080/api/v1"
    // If running on a physical device, replace localhost:
    // static let baseURL = "http://192.168.1.xx:8080/api/v1"
}
```

Make sure it matches your Spring Boot server.

---

### 4. Running the app

1. Open `LMS-iOS/LMSApp/LMSApp.xcodeproj` in Xcode.
2. Choose a simulator (e.g. iPhone 16).
3. Run with `⌘R`.

The app will launch into the **Login** screen.

---

### 5. Auth flow wiring

- **Login**
  - `LoginViewModel.login()` calls `AuthAPI.login`.
  - On success:
    - Saves tokens to Keychain.
    - Navigates to Home via `AuthCoordinator`.
    - Schedules a success banner (“Welcome back”) with `BannerCenter.showAfterNavigation(...)`.
  - On failure:
    - Uses `APIErrorMapper.mapToBanner(error)` to create a banner:
      - `INVALID_CREDENTIALS` → red banner “Invalid credentials. Please try again.”
      - Network down → yellow banner “No internet connection.”
      - 5xx → dark red “Server is currently unreachable.”

- **Register**
  - `RegistrationViewModel.register()` calls `AuthAPI.register`.
  - On success:
    - Navigates back to Login.
    - Schedules success banner: “Account created successfully. Please sign in.”

- **Forgot Password → Verify OTP → Reset Password**
  - `ForgotPasswordViewModel` calls `/forgot-password`:
    - Optional success banner “OTP sent. Check your email.”
  - `VerifyOTPViewModel`:
    - Verifies OTP via `/verify-reset-otp`, receives `resetToken`.
    - Provides a **Resend OTP** button with 2-minute cooldown (`resendCooldownSeconds` + `Task.sleep` loop).
  - `ResetPasswordViewModel`:
    - Calls `/reset-password` with `resetToken` + new password.
    - On success:
      - Navigates to Login.
      - Shows success banner: “Password updated successfully. Please sign in.”
    - On expired token (`RESET_TOKEN_EXPIRED`):
      - Navigates to Login.
      - Shows error banner: “Session timed out. Please try again from the beginning.”

---

### 6. Error handling and banners

All API errors are normalized in three steps:

1. `APIClient` throws `APIError` containing `statusCode`, `message`, `code`.
2. `APIErrorMapper.mapToBanner(_:)` looks at:
   - HTTP status (e.g. 5xx → server banner)
   - Backend `code` (e.g. `OTP_RATE_LIMITED`, `RESET_TOKEN_EXPIRED`, `INVALID_CREDENTIALS`)
   - Network errors (`URLError.notConnectedToInternet`, etc.)
3. Returns:
   - `BannerPayload` – type (success/error/server/network), title, subtitle, auto-dismiss.
   - `goToLogin` flag – whether to send user back to Login.

`BannerCenter` manages current and “pending after navigation” banners:

- `show(banner)` – show immediately on current screen.
- `showAfterNavigation(banner)` – schedule banner to appear on the next screen.
- Each screen’s `.onAppear` calls `bannerCenter.consumePendingIfAny()`.

`FigmaBannerView` renders banners visually as in the Figma designs:

- Green success banner (check icon).
- Red error banner (invalid credentials, validation).
- Dark red server error banner (server down).
- Yellow network banner (no internet, with optional Retry).

---

### 7. OTP resend timer

In `VerifyOTPViewModel`:

- `resendCooldownSeconds` tracks remaining seconds (initially 120 for 2 minutes).
- `resendOtp()` re-calls `/forgot-password` only when `resendCooldownSeconds == 0`.
- A `Task<Void, Never>?` loop decrements every second with `Task.sleep`.
- The button label displays `Resend in 1:59`, `1:58`, … until enabled again.

---

### 8. Recommended environment setup order

1. Start the backend (see `LMS-Backend/README.md` for details).
2. Set `APIConfig.baseURL` to point at the backend.
3. Run the iOS app in Xcode.

With this, you can register, log in, test forgot-password OTP, and verify that different error/success cases display the correct banners and flows on the device.