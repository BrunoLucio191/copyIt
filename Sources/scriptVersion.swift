import AppKit
import Cocoa
import ObjectiveC
import ScreenCaptureKit
import SwiftUI
import Vision

//trying to fix this to work as a terminal script
func printScreen() {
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
                return
            }
            //read text from image
            let result = try await readTextFromImage(de: CGImage)
            pasteboard.clearContents()
            pasteboard.setString(result, forType: .string)
        } catch {

        }

    }
}

func readTextFromImage(de cgImage: CGImage) async throws -> String {

    var request = RecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = [
        Locale.Language(identifier: "pt-BR"), Locale.Language(identifier: "en-US"),
    ]

    let observations = try await request.perform(on: cgImage)
    return observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
}
printScreen()
