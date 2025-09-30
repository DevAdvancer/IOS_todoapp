//
//  AgendaTakerApp.swift
//  AgendaTaker
//
//  Created by Abhirup Kumar on 29/09/25.
//

import SwiftUI

@main
struct AgendaTakerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandMenu("Task") {
                Button("Add New Task") {
                    
                }
                .keyboardShortcut(KeyEquivalent("t"), modifiers: .command)
            }
            
            CommandGroup(after: .newItem){
                Button("Add new Group") {
                    
                }
                .keyboardShortcut(KeyEquivalent("g"), modifiers: .command)
            }
        }
    }
}
