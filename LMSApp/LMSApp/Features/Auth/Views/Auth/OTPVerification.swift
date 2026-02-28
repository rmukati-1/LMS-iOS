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
    
    @State private var otpString: String = ""
    @FocusState private var isOTPFocused: Bool
    
    @StateObject private var viewModel: VerifyOTPViewModel = VerifyOTPViewModel()
    
    var body: some View {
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
                Text("Enter the 6-digit code sent to your email " + emailAddress)
                    .font(.system(size: 18))
                    .foregroundColor(Color.gray)
                Spacer()
            }
            .padding(.top, 2)
            
            ZStack(alignment: .leading) {
                TextField("", text: $otpString)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .autocorrectionDisabled()
                    .focused($isOTPFocused)
                    .frame(width: 1, height: 1)
                    .opacity(0.01)
                    .onChange(of: otpString) { oldValue, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        if filtered.count <= 6 {
                            otpString = filtered
                        } else {
                            otpString = String(filtered.prefix(6))
                        }
                    }

                HStack(spacing: 8) {
                    ForEach(0..<6, id: \.self) { index in
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(white: 0.7), lineWidth: 1)
                                .frame(width: 50, height: 55)
                            Text(otpDigit(at: index))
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
            
            Button ( action: {
                viewModel.email = emailAddress
                viewModel.otp = otpString
                Task {
                    await viewModel.verifyOTP()
                    if viewModel.didVerifySuccessfully {
                        onVerified(viewModel.resetToken)
                    }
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
        .padding(.bottom, 32)
    }

    private func otpDigit(at index: Int) -> String {
        guard index < otpString.count else { return "" }
        return String(otpString[otpString.index(otpString.startIndex, offsetBy: index)])
    }
}

#Preview {
    OTPVerification(emailAddress: "", onBack: {}, onVerified: {_ in })
}

