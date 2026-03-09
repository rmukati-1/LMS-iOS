//
//  OTPVerification.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import Foundation
import SwiftUI

struct OTPVerification: View {
    
    let emailAddress: String
    let onBack: () -> Void
    let onVerified: (String) -> Void
    
    @FocusState private var isOTPFocused: Bool
    @State private var isOTPEmpty: Bool = false
    @EnvironmentObject var bannerCenter: BannerCenter
    
    @StateObject private var viewModel: VerifyOTPViewModel = VerifyOTPViewModel()
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Button(action: {
                        onBack()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(8)
                            .background(
                                Circle()
                                    .fill(Color(white: 0.95))
                            )
                    }
                    Spacer()
                    Color.clear.frame(width: 32, height: 32)
                }
                .padding(.horizontal)
                .padding(.top, 16)
                
                Rectangle()
                    .fill(Color.gray.opacity(0.7))
                    .frame(height: 1)
                
                ScrollView(showsIndicators: false) {
                    if let banner = bannerCenter.current {
                        BannerView(
                            type: banner.type,
                            title: banner.title,
                            subtitle: banner.subtitle,
                            autoDismissSeconds: banner.autoDismissSeconds,
                            onDismiss: { bannerCenter.dismiss() }
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .zIndex(10)
                    }
                    HStack (spacing: 24) {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.blue.opacity(0.3))
                            .frame(width: 72, height: 72)
                            .overlay {
                                Image(systemName: "envelope.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(Color.blue)
                            }
                            .padding(.top, 24)
                        Spacer()
                    }
                    
                    HStack {
                        Text("Verify Your Email")
                            .font(.system(size: 24))
                            .foregroundColor(Color.black)
                        Spacer()
                    }
                    .padding(.top, 16)
                    
                    HStack {
                        Text("Enter the 6-digit code sent to your email " + viewModel.email)
                            .font(.system(size: 18))
                            .foregroundColor(Color.gray)
                        Spacer()
                    }
                    .padding(.top, 2)
                    
                    ZStack(alignment: .leading) {
                        TextField("", text: $viewModel.otp)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .autocorrectionDisabled()
                            .focused($isOTPFocused)
                            .frame(width: 1, height: 1)
                            .opacity(0.01)
                            .onChange(of: viewModel.otp) { oldValue, newValue in
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered.count <= 6 {
                                    viewModel.otp = filtered
                                } else {
                                    viewModel.otp = String(filtered.prefix(6))
                                }
                            }.onChange(of: viewModel.otp) {
                                isOTPEmpty = viewModel.otp.isEmpty
                            }
                        
                        HStack(spacing: 8) {
                            ForEach(0..<6, id: \.self) { index in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(viewModel.shouldShowOtpLengthError || isOTPEmpty ? Color.red.opacity(0.7) : Color(white: 0.7), lineWidth: 1)
                                        .frame(width: 50, height: 55)
                                    Text(viewModel.otpDigit(at: index))
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.black)
                                }
                                .frame(width: 50, height: 55)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            isOTPFocused = true
                        }
                    }
                    .padding(.top, 16)
                    
                    if viewModel.shouldShowOtpLengthError || isOTPEmpty {
                        Text("Please enter all 6 digits.")
                            .font(.system(size: 12))
                            .foregroundColor(Color.red)
                    }
                    
                    Button {
                        Task { await viewModel.resendOtp() }
                    } label: {
                        Text(viewModel.resendLabel)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .disabled(!viewModel.canResendOtp)
                    .opacity(viewModel.canResendOtp ? 1 : 0.5)
                    
                    if viewModel.resendCooldownSeconds > 0 {
                        Text("You can resend after \(viewModel.resendCooldownSeconds) seconds")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Button ( action: {
                        if viewModel.isVerifyEnabled {
                            Task {
                                await viewModel.verifyOTP()
                                if viewModel.didVerifySuccessfully {
                                    onVerified(viewModel.resetToken)
                                }
                            }
                        } else {
                            isOTPEmpty = viewModel.otp.isEmpty
                        }
                    }) {
                        Text("Verify & Proceed")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.blue)
                            )
                    }
                    .padding(.top, 16)
                    
                    Spacer(minLength: 16)
                }
                .padding(.horizontal, 12)
                .padding(.top, 16)
            }
            
            if viewModel.isLoading {
                ArcLoader()
                    .allowsHitTesting(true)
            }
        }
        .onAppear {
            viewModel.bannerCenter = bannerCenter
            bannerCenter.consumePendingIfAny()
            viewModel.email = emailAddress
            viewModel.startResendCooldown(seconds: 60)
        }.onDisappear {
            viewModel.stopResendTimer()
        }
    }
}

#Preview {
    OTPVerification(emailAddress: "", onBack: {}, onVerified: {_ in }).environmentObject(BannerCenter())
}

