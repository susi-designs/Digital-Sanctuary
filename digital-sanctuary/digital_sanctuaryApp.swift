//
//  digital_sanctuaryApp.swift
//  digital-sanctuary
//
//  Created by Rama Lakshmi on 6/18/26.
//

import SwiftUI
import CoreData

@main
struct digital_sanctuaryApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
