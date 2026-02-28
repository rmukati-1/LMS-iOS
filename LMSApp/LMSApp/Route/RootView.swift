//
//  RootView.swift
//  LMSApp
//
//  Created by Ishika Thakur on 27/02/26.
//

import SwiftUI

struct RootView: View {
    
    @StateObject private var appRouter = AppRouter()
    
    var body: some View {
        switch appRouter.currentRoute {
        case .auth:
            AuthFlowView()
                .environmentObject(appRouter)
            
        case .main:
            EmptyView()
          //  MainRootView().environmentObject(appRouter)
        }
    }
}
