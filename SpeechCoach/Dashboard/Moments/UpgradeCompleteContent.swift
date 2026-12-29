import SwiftUI

struct UpgradeCompleteContent: View {
    let sentence: String?
    let owned: Int

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            if let sentence {
                Text("“\(sentence)”").font(Theme.Fonts.phrase)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if owned > 0 {
                Text("\(owned) \(owned == 1 ? "word or phrase is" : "words and phrases are") yours").font(Theme.Fonts.body)
            }
        }
    }
}
