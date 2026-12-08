//
//  GlobalToastManager.swift
//  Seahorse
//
//  Created by caishilin on 2026/03/30.
//

import SwiftUI

/// Global toast state manager that can be observed by any view
@MainActor
class GlobalToastManager: ObservableObject {
    static let shared = GlobalToastManager()

    @Published var isPresented = false
    @Published var message: LocalizedMessage = ""
    @Published var icon = "checkmark.circle.fill"

    private init() {}

    func show(message: String, icon: String = "checkmark.circle.fill") {
        show(localizedMessage: LocalizedMessage(stringLiteral: message), icon: icon)
    }

    func show(localizedMessage: LocalizedMessage, icon: String = "checkmark.circle.fill") {
        self.message = localizedMessage
        self.icon = icon
        self.isPresented = true
    }
}
