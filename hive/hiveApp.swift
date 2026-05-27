//
//  hiveApp.swift
//  hive
//
//  Created by Matt Aronson on 5/26/26.
//

import SwiftUI

@main
struct hiveApp: App {
    @State private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authManager)
        }
    }
}
