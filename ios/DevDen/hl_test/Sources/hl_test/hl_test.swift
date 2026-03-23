import Foundation
import HighlightSwift

@main
struct App {
    static func main() async {
        let hl = Highlight()
        do {
            let res = try await hl.request("let x = 10", mode: .automatic)
            print("OK", res.highlightJSResult.languageName)
            print(res.attributedText)
        } catch {
            print("ERROR", error)
        }
    }
}
