import SwiftUI

private enum MailStyle {
    static var ink: Color { PMDThemeManager.shared.current.background }
    static var panel: Color { PMDThemeManager.shared.current.cardBackground }
    static var gold: Color { PMDThemeManager.shared.current.gold }
    static var mint: Color { PMDThemeManager.shared.current.accent }
    static var text: Color { PMDThemeManager.shared.current.primaryText }
    static var onGold: Color { PMDThemeManager.shared.current.inkText }
    static func name(_ c: Character) -> String {
        switch c {
        case "#": return "Hash"
        case "%": return "Percent"
        case "=": return "Equals"
        case "+": return "Plus"
        case "-": return "Minus"
        case "&": return "Ampersand"
        case "@": return "At sign"
        case "0": return "Zero"
        case "1": return "One"
        default: return c.isNumber ? "Digit \(c)" : "Letter \(c)"
        }
    }
}

private struct MailButton: ButtonStyle {
    var accent: Bool = false
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    func makeBody(configuration: Configuration) -> some View {
        let t = themeMgr.current
        configuration.label
            .font(.headline.bold())
            .multilineTextAlignment(.center)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(accent ? t.gold : t.cardBackground, in: RoundedRectangle(cornerRadius: 12))
            .foregroundColor(accent ? t.inkText : t.primaryText)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(accent ? Color.clear : t.cardBorder.opacity(0.32), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}

private struct PasswordLayout {
    let widths: [Int]
    var line: Int { widths.reduce(0,+) }
    init(_ count: Int) { widths = count == 34 ? [5,7,5] : [6,6,6] }
    func start(_ index: Int) -> Int {
        let row = index / line
        let offset = index % line
        if offset < widths[0] { return row * line }
        if offset < widths[0] + widths[1] { return row * line + widths[0] }
        return row * line + widths[0] + widths[1]
    }
    func group(_ index: Int) -> Int {
        let pos = start(index) % line
        return pos == 0 ? 0 : (pos == widths[0] ? 1 : 2)
    }
    func position(_ index: Int) -> String {
        "Row \(index / line + 1)   •   Group \(group(index)+1)   •   Key \(index-start(index)+1)"
    }
}

// Three groups per DS row. Only the selected group is enlarged, so the
// current symbol never depends on fitting all 18 columns across a phone.
private struct MailGroup: View {
    let characters: [Character]
    let index: Int
    let select: (Int) -> Void
    var body: some View {
        let layout = PasswordLayout(characters.count)
        let first = layout.start(index)
        let width = layout.widths[layout.group(index)]
        VStack(spacing: 8) {
            Text(layout.position(index)).font(.headline).foregroundColor(MailStyle.mint)
            HStack(spacing: 3) {
                ForEach(first..<(first + width), id: \.self) { p in
                    let symbol = characters[p]
                    Button { select(p) } label: {
                        Text(symbol == " " ? "–" : String(symbol))
                            .font(.system(size: 34, weight: .bold, design: .monospaced))
                            .frame(maxWidth: .infinity, minHeight: 55)
                            .foregroundColor(index == p ? MailStyle.onGold : MailStyle.text)
                            .background(index == p ? MailStyle.gold : MailStyle.panel,
                                        in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Key \(p-first+1), " + (symbol == " " ? "blank" : MailStyle.name(symbol)))
                    .accessibilityAddTraits(index == p ? .isSelected : [])
                }
            }
        }
    }
}

private struct MailOverview: View {
    let characters: [Character]
    let select: (Int) -> Void
    var body: some View {
        let layout = PasswordLayout(characters.count)
        VStack(alignment: .leading, spacing: 10) {
            ForEach(0..<(characters.count / layout.line), id: \.self) { row in
                Text("Row \(row+1)").font(.headline).foregroundColor(MailStyle.mint)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { groups(row, layout) }
                    VStack(spacing: 6) { groups(row, layout) }
                }
            }
        }
    }
    @ViewBuilder private func groups(_ row: Int, _ layout: PasswordLayout) -> some View {
        ForEach(0..<3, id: \.self) { g in
            let start = row * layout.line + layout.widths.prefix(g).reduce(0,+)
            let text = String(characters[start..<(start+layout.widths[g])]).replacingOccurrences(of: " ", with: "_")
            Button { select(start) } label: {
                Text(text).font(.system(.title2, design: .monospaced).bold())
                    .fixedSize().padding(.horizontal, 6).frame(minHeight: 46)
                    .foregroundColor(g == 1 ? MailStyle.gold : MailStyle.text)
                    .background(MailStyle.panel, in: RoundedRectangle(cornerRadius: 8))
            }.buttonStyle(.plain)
             .accessibilityLabel("Row \(row+1), group \(g+1), " + text.map(String.init).joined(separator: " "))
        }
    }
}

struct RescueConverterView: View {
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    let region: GameRegion
    let onSaveCode: (String, String) -> Void
    @SceneStorage("sosDraft54") private var draft = String(repeating: " ", count: 54)
    @State private var reply = ""
    @State private var notice = ""
    @State private var editing = false
    @State private var scanning = false
    @State private var reading = false
    @State private var cursor = 0
    @State private var saved = false
    @State private var copied = false
    private var filled: Int { draft.filter { $0 != " " }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Label("SOS Mail", systemImage: "envelope.fill").font(.largeTitle.bold())
                    .foregroundColor(MailStyle.gold)
                if region != .europe {
                    Text("Select Europe (C2SP) above. Other rescue formats have not been verified.").font(.title3)
                } else {
                    Text("\(filled) of 54 entered").font(.headline)
                    Button(filled == 0 ? "Enter SOS password" : "Review or correct SOS") {
                        cursor = draft.firstIndex(of: " ").map { draft.distance(from: draft.startIndex, to: $0) } ?? 0
                        editing = true
                    }.buttonStyle(MailButton(accent: true))
                    HStack {
                        Button("Paste") { accept(UIPasteboard.general.string ?? "") }
                        Button("Scan 3DS") { scanning = true }
                    }.buttonStyle(MailButton())
                    if !notice.isEmpty { Text(notice).font(.title3.bold()).foregroundColor(MailStyle.gold) }
                    if filled == 54 {
                        Button("Create A-OK reply") { convert() }.buttonStyle(MailButton(accent: true))
                        if !reply.isEmpty {
                            Button("Read reply one key at a time") { reading = true }.buttonStyle(MailButton())
                            HStack {
                                Button(copied ? "Copied" : "Copy") {
                                    UIPasteboard.general.string = reply
                                    copied = true
                                }
                                Button(saved ? "Saved" : "Save") {
                                    guard !saved else { return }
                                    onSaveCode("A-OK Rescue", reply)
                                    saved = true
                                }
                            }.buttonStyle(MailButton())
                            Text("A-OK reply").font(.title.bold())
                            MailOverview(characters: Array(PMDCrypto.stripFormatting(reply))) { p in
                                readerIndex = p
                                reading = true
                            }
                        }
                    }
                    Text("Password rescues can’t include an item. This converter still needs a real rescue test.")
                        .font(.body)
                }
            }
            .foregroundColor(MailStyle.text).padding()
        }
        .background(MailStyle.ink)
        .fullScreenCover(isPresented: $editing) {
            RescueEditor(draft: $draft, cursor: $cursor)
        }
        .sheet(isPresented: $scanning) {
            CameraOCRView(expectedLength: 54) { accept($0) }
        }
        .fullScreenCover(isPresented: $reading) {
            StepByStep3DSEntryView(title: "A-OK reply", formattedCode: reply, groupSize: 6, start: readerIndex)
        }
        .onChange(of: draft) { _ in resetReply() }
        .onChange(of: region) { _ in resetReply() }
    }
    @State private var readerIndex = 0

    private func resetReply() {
        reply = ""
        notice = ""
        saved = false
        copied = false
        readerIndex = 0
    }

    private func accept(_ raw: String) {
        resetReply()
        let clean = PMDCrypto.rescueText(raw)
        guard (1...54).contains(clean.count), clean.allSatisfy({ PMDCrypto.skyCharset.contains($0) }) else {
            notice = "Use only the SOS password, up to 54 symbols. Your entry is unchanged."
            return
        }
        draft = clean.padding(toLength: 54, withPad: " ", startingAt: 0)
    }

    private func convert() {
        do {
            let next = try PMDCrypto.convertSOSToAOK(sosInput: draft, region: region)
            reply = next
            notice = ""
            readerIndex = 0
            reading = true
        } catch {
            resetReply()
            notice = error.localizedDescription
        }
    }
}

private struct RescueEditor: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @Binding var draft: String
    @Binding var cursor: Int
    @AppStorage("largeRescueKeys") private var larger = false
    @State private var clearing = false
    @State private var overview = false
    private let keys = Array("CFHJKMNPQRSTWXY0123456789&#+-%=@")
    private var filled: Int { draft.filter { $0 != " " }.count }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Button("Close") { dismiss() }
                Spacer()
                Text("\(filled) / 54").monospacedDigit()
                Spacer()
                Button(overview ? "Keys" : "All rows") { overview.toggle() }
            }.font(.headline).frame(minHeight: 44)
            MailGroup(characters: Array(draft), index: cursor) { cursor = $0 }
            HStack {
                Button { cursor = max(0, cursor - 1) } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Previous position")
                Button("Erase") {
                    var chars = Array(draft)
                    if chars[cursor] == " " && cursor > 0 { cursor -= 1 }
                    chars[cursor] = " "
                    draft = String(chars)
                }
                Button { cursor = min(53, cursor + 1) } label: { Image(systemName: "chevron.right") }
                    .accessibilityLabel("Next position")
            }.buttonStyle(MailButton())
            ScrollView {
                if overview {
                    Text("Tap a group to edit it.").font(.headline)
                    MailOverview(characters: Array(draft)) { cursor = $0; overview = false }
                } else {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: larger ? 4 : 5), spacing: 6) {
                        ForEach(keys, id: \.self) { c in
                            Button {
                                var chars = Array(draft)
                                chars[cursor] = c
                                draft = String(chars)
                                if cursor < 53 { cursor += 1 }
                            } label: {
                                Text(String(c))
                                    .font(.system(size: larger ? 42 : 32, weight: .bold, design: .monospaced))
                                    .frame(maxWidth: .infinity, minHeight: larger ? 65 : 49)
                                    .background(MailStyle.panel, in: RoundedRectangle(cornerRadius: 9))
                                    .foregroundColor(c.isLetter ? MailStyle.text : c.isNumber ? MailStyle.mint : MailStyle.gold)
                            }.buttonStyle(.plain).accessibilityLabel(MailStyle.name(c))
                        }
                    }
                }
                Button("Clear all 54 positions") { clearing = true }
                    .font(.headline).padding()
            }
            HStack {
                Button(larger ? "Smaller keys" : "Larger keys") { larger.toggle() }
                    .buttonStyle(MailButton())
                Button(filled == 54 ? "Done" : "Keep draft") { dismiss() }
                    .buttonStyle(MailButton(accent: true))
            }
        }
        .foregroundColor(MailStyle.text).padding(.horizontal, 12).padding(.bottom, 6)
        .background(MailStyle.ink.ignoresSafeArea())
        .confirmationDialog("Clear the entire SOS password?", isPresented: $clearing, titleVisibility: .visible) {
            Button("Clear password", role: .destructive) {
                draft = String(repeating: " ", count: 54)
                cursor = 0
            }
        }
    }
}

struct StepByStep3DSEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var themeMgr = PMDThemeManager.shared
    @AppStorage("mailGiantCharacter") private var giant = true
    @State private var index: Int
    @State private var overview = false
    private let chars: [Character]
    private let title: String

    init(title: String, formattedCode: String, groupSize: Int, start: Int = 0) {
        self.title = title
        let code = Array(PMDCrypto.rescueText(formattedCode))
        chars = code
        _index = State(initialValue: max(0, min(start, code.count - 1)))
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Button("Close") { dismiss() }
                Spacer()
                Button(overview ? "One key" : "All rows") { overview.toggle() }
            }.font(.headline).frame(minHeight: 44)
            if chars.count == 54 || chars.count == 34 {
                ScrollView {
                    VStack(spacing: 12) {
                        Text(title).font(.title2.bold()).multilineTextAlignment(.center)
                        if overview {
                            Text("Tap a group to start there.")
                            MailOverview(characters: chars) { index = $0; overview = false }
                        } else {
                            Text("Character \(index+1) of \(chars.count)").font(.title3.bold()).monospacedDigit()
                            ProgressView(value: Double(index+1), total: Double(chars.count)).tint(MailStyle.gold)
                            Button { advance() } label: {
                                VStack(spacing: 0) {
                                    Text(String(chars[index]))
                                        .font(.system(size: giant ? 176 : 112, weight: .bold, design: .monospaced))
                                    Text(MailStyle.name(chars[index])).font(.title.bold()).padding(.bottom, 12)
                                }
                                .frame(maxWidth: .infinity)
                                .foregroundColor(MailStyle.onGold)
                                .background(MailStyle.gold, in: RoundedRectangle(cornerRadius: 20))
                            }.buttonStyle(.plain)
                             .accessibilityLabel("\(MailStyle.name(chars[index])), character \(index+1) of \(chars.count)")
                             .accessibilityHint("Advance one character")
                            MailGroup(characters: chars, index: index) { index = $0 }
                            Button(giant ? "Smaller character" : "Larger character") { giant.toggle() }
                                .font(.headline).padding(10)
                            if index == chars.count-1 { Text("Last key. Select END on the DS after entering it.").font(.headline) }
                        }
                    }
                }
                if !overview {
                    HStack {
                        Button("Back") { index = max(0, index-1) }
                            .buttonStyle(MailButton()).disabled(index == 0).opacity(index == 0 ? 0.5 : 1)
                        Button(index == chars.count-1 ? "Done" : "Next") {
                            if index == chars.count-1 { dismiss() } else { advance() }
                        }.buttonStyle(MailButton(accent: true))
                    }
                }
            } else {
                Text("This saved password has an unexpected length. Check the original code.").font(.title2)
            }
        }
        .foregroundColor(MailStyle.text).padding(.horizontal, 12).padding(.bottom, 8)
        .background(MailStyle.ink.ignoresSafeArea())
        .onChange(of: index) { position in
            if UIAccessibility.isVoiceOverRunning {
                UIAccessibility.post(notification: .announcement,
                    argument: "\(MailStyle.name(chars[position])), \(PasswordLayout(chars.count).position(position))")
            }
        }
    }

    private func advance() {
        guard index + 1 < chars.count else { return }
        index += 1
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
