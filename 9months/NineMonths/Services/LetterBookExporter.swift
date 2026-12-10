import UIKit

/// Builds a printable PDF "book" of every letter: a cover page, then one
/// chapter per week with the prompt, the photo, and the letter text.
enum LetterBookExporter {
    private static let page = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter, points
    private static let margin: CGFloat = 64

    static func makePDF(entries: [JournalEntry], profile: PregnancyProfile) -> URL? {
        let contentWidth = page.width - margin * 2
        let ink = UIColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1)
        let soft = UIColor(red: 0.42, green: 0.45, blue: 0.52, alpha: 1)

        let serif = { (size: CGFloat, weight: UIFont.Weight) -> UIFont in
            let base = UIFont.systemFont(ofSize: size, weight: weight)
            if let d = base.fontDescriptor.withDesign(.serif) { return UIFont(descriptor: d, size: size) }
            return base
        }

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextTitle as String: profile.personalize("Letters to {Baby}"),
            kCGPDFContextAuthor as String: profile.dadName.isEmpty ? "Dad" : profile.dadName,
        ]

        let renderer = UIGraphicsPDFRenderer(bounds: page, format: format)
        let data = renderer.pdfData { ctx in
            // Cover
            ctx.beginPage()
            let title = profile.personalize("Letters to {Baby}")
            let byline = profile.dadName.isEmpty ? "From Dad" : "From \(profile.dadName)"
            let span: String = {
                guard let first = entries.first, let last = entries.last else { return "" }
                return "Weeks \(first.week) to \(last.week) · Due \(profile.dueDate.formatted(date: .long, time: .omitted))"
            }()
            draw(title, font: serif(40, .bold), color: ink, in: CGRect(x: margin, y: 280, width: contentWidth, height: 120), align: .center)
            draw(byline, font: serif(20, .regular), color: soft, in: CGRect(x: margin, y: 400, width: contentWidth, height: 30), align: .center)
            draw(span, font: .systemFont(ofSize: 12, weight: .medium), color: soft, in: CGRect(x: margin, y: 440, width: contentWidth, height: 20), align: .center)
            draw("Written while we waited for you.", font: serif(14, .regular), color: soft,
                 in: CGRect(x: margin, y: page.height - margin - 20, width: contentWidth, height: 20), align: .center)

            // Letters
            for entry in entries {
                ctx.beginPage()
                var y = margin

                draw("WEEK \(entry.week)", font: .systemFont(ofSize: 12, weight: .bold), color: soft,
                     in: CGRect(x: margin, y: y, width: contentWidth, height: 16), align: .left, kern: 2)
                y += 22
                let promptText = "“\(profile.personalize(entry.prompt))”"
                let promptFont = serif(20, .semibold)
                let promptHeight = height(of: promptText, font: promptFont, width: contentWidth)
                draw(promptText, font: promptFont, color: ink, in: CGRect(x: margin, y: y, width: contentWidth, height: promptHeight + 4), align: .left)
                y += promptHeight + 10
                draw(entry.createdAt.formatted(date: .long, time: .omitted), font: .systemFont(ofSize: 11), color: soft,
                     in: CGRect(x: margin, y: y, width: contentWidth, height: 14), align: .left)
                y += 30

                if let file = entry.photoFilename, let image = PhotoStore.load(file) {
                    let maxH: CGFloat = 280
                    let ratio = image.size.height / max(image.size.width, 1)
                    let h = min(contentWidth * ratio, maxH)
                    let w = h / max(ratio, 0.01)
                    let rect = CGRect(x: margin + (contentWidth - w) / 2, y: y, width: w, height: h)
                    UIBezierPath(roundedRect: rect, cornerRadius: 10).addClip()
                    image.draw(in: rect)
                    ctx.cgContext.resetClip()
                    y += h + 24
                }

                // Body text, paginated with TextKit.
                let para = NSMutableParagraphStyle()
                para.lineSpacing = 5
                para.paragraphSpacing = 10
                let body = NSAttributedString(string: entry.text, attributes: [
                    .font: serif(14, .regular),
                    .foregroundColor: ink,
                    .paragraphStyle: para,
                ])
                let storage = NSTextStorage(attributedString: body)
                let layout = NSLayoutManager()
                storage.addLayoutManager(layout)

                var first = true
                var laidOut = 0
                var guardCount = 0
                while laidOut < layout.numberOfGlyphs && guardCount < 200 {
                    guardCount += 1
                    let top = first ? y : margin
                    let height = page.height - margin - top
                    if !first { ctx.beginPage() }
                    first = false
                    guard height > 40 else { continue }
                    let container = NSTextContainer(size: CGSize(width: contentWidth, height: height))
                    container.lineFragmentPadding = 0
                    layout.addTextContainer(container)
                    let range = layout.glyphRange(for: container)
                    layout.drawBackground(forGlyphRange: range, at: CGPoint(x: margin, y: top))
                    layout.drawGlyphs(forGlyphRange: range, at: CGPoint(x: margin, y: top))
                    laidOut = NSMaxRange(range)
                }
            }
        }

        let safeName = profile.babyDisplay.replacingOccurrences(of: " ", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Letters-to-\(safeName).pdf")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    private static func draw(_ text: String, font: UIFont, color: UIColor, in rect: CGRect,
                             align: NSTextAlignment, kern: CGFloat = 0) {
        let para = NSMutableParagraphStyle()
        para.alignment = align
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font, .foregroundColor: color, .paragraphStyle: para, .kern: kern,
        ]
        (text as NSString).draw(with: rect, options: [.usesLineFragmentOrigin], attributes: attrs, context: nil)
    }

    private static func height(of text: String, font: UIFont, width: CGFloat) -> CGFloat {
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font], context: nil)
        return ceil(rect.height)
    }
}
