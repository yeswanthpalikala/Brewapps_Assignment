//
//  Brewapps_AssignmentApp.swift
//  Brewapps_Assignment
//
//  Created by Kishore Kumar on 13/01/26.
//

import SwiftUI

@main
struct Brewapps_AssignmentApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            AuthView()
                .environmentObject(authViewModel)
        }
    }
}
