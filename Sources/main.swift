import AppKit
import Cocoa
import ObjectiveC
import ScreenCaptureKit
import SwiftUI
import Vision

class Scriptdelegate: NSObject, NSApplicationDelegate {
    var statusBarItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let statusBar = NSStatusBar.system
        let statusBarMenu = NSMenu(title: "screenCaptureMenuApp")
        let config = NSImage.SymbolConfiguration(scale: .large)
        statusBarItem = statusBar.statusItem(withLength: NSStatusItem.variableLength)
        statusBarItem.button?.image = NSImage(
            systemSymbolName: "text.viewfinder",
            accessibilityDescription: "Capturar texto",
        )?.withSymbolConfiguration(config)

        statusBarItem.isVisible = true
        statusBarItem.menu = statusBarMenu

        let item = statusBarMenu.addItem(
            withTitle: "Capture Text", action: #selector(Scriptdelegate.printScreen),
            //add / char to be one shortcut
            keyEquivalent: String(Character(UnicodeScalar("\u{002F}")))
        )
        item.keyEquivalentModifierMask = [.command, .shift]

        //close the windows in the opening
        if let window = NSApplication.shared.windows.first {
            window.close()
        }
    }
    @objc func printScreen() {
        //last image from clipboard
        //
        Task {
            do {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                process.arguments = ["-i", "-c"]
                try process.run()
                process.waitUntilExit()
            }
            do {
                let pasteboard = NSPasteboard.general

                guard
                    let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)!
                        .first as? NSImage,

                    let CGImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
                else {
                    print("No Image")
                    return
                }
                //read text from image
                let result = try await Scriptdelegate.readTextFromImage(de: CGImage)
                pasteboard.clearContents()
                pasteboard.setString(result, forType: .string)

            } catch {
                print("Error capturing the Image")

            }

        }
    }
    class
        func readTextFromImage(de cgImage: CGImage) async throws -> String
    {

        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = [
            Locale.Language(identifier: "pt-BR"), Locale.Language(identifier: "en-US"),
        ]

        let observations = try await request.perform(on: cgImage)
        return observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
    }
}

struct ContentView: View {
    var body: some View {
    }
}

struct MeuApp: App {

    @NSApplicationDelegateAdaptor(Scriptdelegate.self) var AppDelegate
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
MeuApp.main()
