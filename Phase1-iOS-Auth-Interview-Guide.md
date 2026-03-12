## EduTrack AI – Phase 1 iOS Auth Interview Guide

This guide summarizes the **Phase 1 iOS auth implementation** so you can explain it clearly in interviews, from basics to advanced topics.

It focuses on:

- SwiftUI + MVVM structure.
- Networking with `URLSession` + async/await.
- Secure token storage with Keychain.
- Screens: Login, Register, Forgot Password, Verify OTP, Reset Password.
- Error handling with banners and loaders.

---

### 1. High‑level story (2–3 minute overview)

- **Tech stack**: Swift 5.9, SwiftUI, MVVM, async/await, URLSession, Keychain, AVFoundation (later for video).
- **Phase 1 goal**: build a robust auth layer that talks to the Spring Boot backend:
  - Login / register.
  - Forgot password → OTP → reset password.
  - Securely store access + refresh tokens.
  - Show clear errors and success messages via banners.
- **Architecture**:
  - `View` (SwiftUI) ←→ `ViewModel` (ObservableObject) ←→ `AuthAPI` ←→ `APIClient`.
  - Global state for banners (`BannerCenter`).

Interview soundbite:  
> “On iOS I used SwiftUI with MVVM. Each screen has a ViewModel that calls an `AuthAPI`, which wraps a generic `APIClient` using async/await. Tokens are stored securely in the Keychain, and a shared `BannerCenter` shows consistent error/success banners across the app.”

---

### 2. Networking: APIClient and APIError

**Code you mention**: `APIClient`, `APIError`, `ErrorEnvelope`.

- `APIClient` responsibilities:
  - Build `URLRequest` with method, path, headers, JSON body.
  - Call `URLSession.data(for:)` with async/await.
  - Decode responses with `JSONDecoder`.
  - For non‑2xx responses, decode error payload and throw `APIError`.

Example structure:

- `ErrorEnvelope` matches backend error JSON:

```swift
struct ErrorEnvelope: Decodable {
    let message: String?
    let code: String?
    let status: Int?
    let timestamp: String?
}
```

- `APIError` is a Swift `Error`:

```swift
struct APIError: Error {
    let statusCode: Int?
    let message: String?
    let code: String?
    let data: Data?

    var localizedDescription: String {
        message ?? "Something went wrong"
    }
}
```

- In `APIClient.request`:
  - On 2xx: decode `T` and return it.
  - On non‑2xx: try decoding `ErrorEnvelope` and throw `APIError(statusCode: http.statusCode, message: env.message, code: env.code, data: data)`.

Why this is good:

- All errors are **normalized** into `APIError`.
- You keep backend and iOS logically decoupled but consistent: backend uses `ErrorCode`, iOS sees `code` and maps to banners.

Alternatives:

- Throw `URLError` and parse status codes manually in every ViewModel (more duplication).
- Use third‑party networking libraries; you chose to stay with `URLSession` + async/await for clarity and control.

---

### 3. AuthAPI and DTOs

**Code you mention**: `AuthAPI`, auth request/response models.

- `AuthAPI` is a small wrapper around `APIClient` with type‑safe methods:
  - `login(email:password:)`
  - `register(name:email:password:)`
  - `forgotPassword(email:)`
  - `verifyOtp(email:otp:)`
  - `resetPassword(resetToken:newPassword:)`

Each method:

- Constructs a request DTO (Swift struct).
- Calls `client.request(method:path:body:)`.
- Returns a typed response (e.g. `LoginResponse` with tokens, user info).

Why:

- Keeps **ViewModels very clean**: they do not know URLs or HTTP details.
- Makes it trivial to change paths or add headers later.

---

### 4. Secure token storage with Keychain

**Code you mention**: `KeychainManager`.

- Role:
  - Save access token and refresh token securely.
  - Read tokens when needed (for protected APIs in Phase 2).
  - Remove tokens on logout or session expiry.

Why Keychain?

- Keychain is:
  - Encrypted at rest with **AES‑256**.
  - Accessible across app launches.
  - Protected by system security mechanisms (device lock, Secure Enclave).
- Alternatives:
  - `UserDefaults` or file storage → not acceptable for tokens (plaintext, easy to extract).

Interview soundbite:  
> “I store JWT tokens in the Keychain, not UserDefaults, because it’s encrypted and designed for secrets. That’s the recommended approach for access/refresh tokens or API keys.”

---

### 5. SwiftUI + MVVM structure for Auth

**Code you mention**: `LoginView`, `LoginViewModel`, `RegistrationViewModel`, `VerifyOTPViewModel`, `ResetPasswordViewModel`.

- Each screen:
  - Uses a `ViewModel` annotated with `@StateObject` or injected.
  - ViewModel is `@MainActor` and `ObservableObject`.
  - Exposes `@Published` properties for form fields (`email`, `password`, etc.), `isLoading`, and sometimes `didXxxSuccessfully`.
  - Has one or more async methods (`login()`, `register()`, `sendOtp()`, `verifyOtp()`, `resetPassword()`).

Example patterns:

- Computed property for button enable state:

```swift
var isLoginButtonEnabled: Bool {
    isValidEmail(email.trimmingCharacters(in: .whitespaces)) &&
    !password.isEmpty &&
    !isLoading
}
```

- Async action with loading and error handling:

```swift
func login() async {
    errorMessage = nil

    // simple validation
    guard !email.isEmpty else {
        errorMessage = "Please enter your email"
        return
    }
    guard !password.isEmpty else {
        errorMessage = "Please enter your password"
        return
    }

    isLoading = true
    defer { isLoading = false }

    do {
        let response = try await authAPI.login(email: trimmedEmail, password: password)
        try keychain.saveTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
        didLoginSuccessfully = true
    } catch {
        let mapped = APIErrorMapper.mapToBanner(error)
        errorMessage = mapped.banner.title
        bannerCenter.show(mapped.banner)
    }
}
```

Why MVVM with SwiftUI:

- Separates UI from business logic.
- Easy to test ViewModels independently from Views.
- Works well with `@StateObject` and `@Published`.

---

### 6. OTP and reset password UX details

**Key parts**: `OTPVerificationView`, `VerifyOTPViewModel`, resend timer.

- UX improvements:
  - Single hidden `TextField` to capture OTP digits → avoids focus/beep issues.
  - Visual boxes show each digit, taps focus the hidden text field.
  - `onChange` is used carefully to avoid “Publishing changes from within view updates” warnings.

- Resend OTP timer:
  - `@Published var resendCooldownSeconds: Int = 0`.
  - `Task<Void, Never>?` that decrements once per second using `Task.sleep`.
  - Button is disabled while cooldown > 0, label shows `Resend in 1:59`, etc.

Why:

- Better UX and **prevents hammering** the forgot-password endpoint.
- Matches backend rate limit (max 5 OTP / 15 minutes).

---

### 7. Banners and error handling

**Code you mention**: `BannerPayload`, `BannerCenter`, `FigmaBannerView`, `APIErrorMapper`.

- `BannerPayload`:
  - `type` (success, error, serverError, networkError),
  - `title`, `subtitle`,
  - `autoDismissSeconds`,
  - optional `onRetry` closure for network errors.

- `BannerCenter` (EnvironmentObject):
  - `current` – currently visible banner.
  - `pendingAfterNavigation` – banner to show on next screen.
  - Methods:
    - `show(banner)`,
    - `showAfterNavigation(banner)`,
    - `consumePendingIfAny()`,
    - `dismiss()`.

- `FigmaBannerView`:
  - Renders the banner visually (colors, icon, close button, optional Retry).
  - Handles optional auto‑dismiss with a small `Task { try? await Task.sleep(...) }`.

- `APIErrorMapper`:
  - Looks at `APIError.code` and `statusCode`, plus `URLError` cases.
  - Maps to:
    - Invalid credentials → error banner: “Invalid credentials. Please try again.”
    - OTP expired → error banner: “OTP expired. Please resend OTP.”
    - Reset token expired → error banner and `goToLogin = true` (session timed out).
    - OTP rate limited → error banner: “Too many OTP requests. Please try again later.”
    - 5xx → serverError banner: “Server is currently unreachable. Try again later.”
    - Network offline → networkError banner: “No internet connection.”

Why:

- Central place to change wording and behavior for all errors.
- Ensures consistent UX between different screens.

---

### 8. Navigation and success banners (after navigation)

Pattern:

- When a flow ends and you navigate to another screen:
  - Example: register → login, reset password → login, login → home.
  - Use `bannerCenter.showAfterNavigation(successBanner)` **before** routing.
  - On the destination screen’s `.onAppear`, call `bannerCenter.consumePendingIfAny()` so the banner appears once.

Example:

```swift
// After successful registration
bannerCenter.showAfterNavigation(
    BannerPayload(type: .success,
                  title: "Account created successfully",
                  subtitle: "Please sign in.",
                  autoDismissSeconds: 3)
)
coordinator.goToLogin()
```

On `LoginView`:

```swift
.onAppear {
    bannerCenter.consumePendingIfAny()
}
```

Why:

- Users get feedback **on the screen they land on**, not just the screen they just left.
- Makes flows like “Register → Login” and “Reset Password → Login” feel complete.

---

### 9. Common interview questions (iOS side)

**Q: Why SwiftUI + MVVM instead of UIKit + MVC?**  
**A:** SwiftUI with MVVM gives a unidirectional data flow: View reflects the `@Published` state in the ViewModel. It reduces boilerplate, avoids massive view controllers, and works naturally with async/await networking. UIKit + MVC often leads to view controllers doing too much (networking, state, UI).

**Q: How do you handle network errors and server errors?**  
**A:** All network calls go through `APIClient`, which throws `APIError` for non‑2xx responses. I then use `APIErrorMapper` to convert that into a `BannerPayload` with the correct message and type (network/server/validation). A shared `BannerCenter` shows the banner at the top of the screen.

**Q: Why use Keychain for tokens?**  
**A:** Tokens are secrets. Keychain encrypts data, survives app restarts, and is protected by the OS. Storing tokens in UserDefaults or plain files would be insecure because they’re easy to read from a backup or filesystem.

**Q: How do you avoid ‘Publishing changes from within view updates is not allowed’?**  
**A:** I keep validation functions **pure** (they return errors instead of mutating `@Published` state) and only update `@Published` properties inside async actions or explicit event handlers. If I need to update state from `onChange`, I wrap the change in `DispatchQueue.main.async` or a `Task { @MainActor in ... }` so it happens after the current view update cycle.

**Q: How would you extend this auth layer in the future?**  
**A:**  
- Add a token interceptor for protected APIs (Phase 2), so access tokens are attached automatically and 401 errors trigger a single refresh flow.  
- Add biometric unlock for stored tokens using Keychain and LocalAuthentication.  
- Add offline/persistent queues for certain actions (e.g., queued requests when offline).

---

Review this file while looking at your SwiftUI and ViewModel files.  
If you can explain each section in your own words and point to the relevant code, you’ll be ready to answer most iOS‑side questions about auth, networking, and error handling for this project.

