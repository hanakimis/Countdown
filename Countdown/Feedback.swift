//
//  Feedback.swift
//  Countdown
//
//  Feedback on any screen (a screenshot, markup or a voice note), sent to a
//  T3 thread for this repo through Draw Feedback's EmbeddedFeedback package.
//  T3 is connected once, in Draw Feedback, for every app that has it; on a
//  phone where Draw Feedback has never run nothing appears.
//
//  The package is SwiftUI. This app is UIKit, so the overlay is attached
//  through a tiny hosting controller on the root screen, and the settings
//  screen is presented in its own hosting controller.
//

import EmbeddedFeedback
import SwiftUI
import UIKit

@MainActor
enum AppFeedback {
    /// The app's one `FeedbackSettings`. The build stamps `EmbeddedFeedbackEnabled`
    /// (the target's `FEEDBACK_ENABLED` setting) into Info.plist.
    static let settings = FeedbackSettings(
        repository: "github.com/hanakimis/Countdown",
        enabled: Bundle.main.object(forInfoDictionaryKey: "EmbeddedFeedbackEnabled") as? String == "YES"
    )
}

extension UIViewController {
    /// Attaches the feedback overlay (the floating tab and the capture flow)
    /// to the window this screen is in. Call once, on the root screen.
    func attachFeedback(_ settings: FeedbackSettings) {
        let anchor = UIHostingController(rootView: FeedbackAnchor(settings: settings))
        anchor.view.backgroundColor = .clear
        anchor.view.isUserInteractionEnabled = false
        anchor.view.accessibilityElementsHidden = true
        anchor.view.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
        addChild(anchor)
        view.addSubview(anchor.view)
        anchor.didMove(toParent: self)
    }

    /// Presents `FeedbackSettingsView` in its own navigation stack, with Done.
    func presentFeedbackSettings(_ settings: FeedbackSettings) {
        let screen = FeedbackSettingsScreen(settings: settings) { [weak self] in
            self?.dismiss(animated: true)
        }
        present(UIHostingController(rootView: screen), animated: true)
    }
}

/// Draws nothing; `.embeddedFeedback` installs the overlay window beside the app's.
private struct FeedbackAnchor: View {
    let settings: FeedbackSettings

    var body: some View {
        Color.clear
            .embeddedFeedback(settings)
            .environment(settings)
    }
}

private struct FeedbackSettingsScreen: View {
    let settings: FeedbackSettings
    let done: () -> Void

    var body: some View {
        NavigationStack {
            FeedbackSettingsView(settings: settings)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done", action: done)
                    }
                }
        }
        .environment(settings)
    }
}
