import AppKit
import ScreenCaptureKit
import Vision

/* just two functions that use apple own APIs to read text from images and insert
* it in the clipboard */
func getTextFromScreen() async throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    process.arguments = ["-i", "-c"]
    try process.run()
    process.waitUntilExit()
    let pasteboard = NSPasteboard.general

    guard
        let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)!
            .first as? NSImage,

        let CGImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    else {
        return
    }
    //read text from image
    let result = try await getTextFromImage(from: CGImage)
    pasteboard.clearContents()
    pasteboard.setString(result, forType: .string)

}

func getTextFromImage(from cgImage: CGImage) async throws -> String {

    var request = RecognizeTextRequest()
    request.recognitionLevel = .accurate

    //add more Languages identifiers here to provide support for additional languages
    request.recognitionLanguages = [
        Locale.Language(identifier: "pt-BR"), Locale.Language(identifier: "en-US"),
    ]

    let observations = try await request.perform(on: cgImage)
    return observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
}

//run everything
do {
    try await getTextFromScreen()
} catch {
    print("error ocourred while reading the image", error)
}
