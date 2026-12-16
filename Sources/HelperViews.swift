import SwiftUI

// MARK: - Custom 32-Key PMD Sky Keypad (with real ♂ and ♀ keys)
struct PMDCustomKeypad: View {
    @Environment(\.colorScheme) private var scheme
    let onKey: (Character) -> Void
    let onBackspace: () -> Void
    let onClear: () -> Void

    private let rows: [[Character]] = [
        Array("&67NPR89"),
        Array("F0+♂STXY"),
        Array("45MCHJ-K"),
        Array("12=%3Q@W")
    ]

    var body: some View {
        VStack(spacing: 6) {
            ForEach(0..<rows.count, id: \.self) { r in
                HStack(spacing: 5) {
                    ForEach(rows[r], id: \.self) { ch in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onKey(ch)
                        } label: {
                            Text(String(ch))
                                .font(.system(size: 18, weight: .bold, design: .monospaced))
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(PMDTheme.cardBackground(scheme))
                                .foregroundColor(.primary)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(PMDTheme.cardBorder(scheme), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 8) {
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onClear()
                } label: {
                    Label("Clear All", systemImage: "trash")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(Color.red.opacity(0.15))
                        .foregroundColor(.red)
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onBackspace()
                } label: {
                    Label("Backspace", systemImage: "delete.left.fill")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(PMDTheme.accent(scheme).opacity(0.18))
                        .foregroundColor(PMDTheme.accent(scheme))
                        .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(PMDTheme.background(scheme).opacity(0.8))
        .cornerRadius(12)
    }
}

// MARK: - Step-by-Step 3DS Entry Helper Sheet
struct StepByStep3DSEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    let title: String
    let formattedCode: String
    let groupSize: Int

    @State private var currentIndex: Int = 0

    private var chars: [Character] {
        Array(PMDCrypto.stripFormatting(formattedCode))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PMDTheme.background(scheme).ignoresSafeArea()

                VStack(spacing: 20) {
                    // Progress header
                    VStack(spacing: 6) {
                        Text("Character \(min(currentIndex + 1, chars.count)) of \(chars.count)")
                            .font(.headline)
                            .foregroundColor(PMDTheme.accent(scheme))

                        ProgressView(value: Double(min(currentIndex + 1, chars.count)), total: Double(max(chars.count, 1)))
                            .tint(PMDTheme.gold(scheme))
                            .padding(.horizontal)
                    }

                    // Giant current character card (tap anywhere on card to advance)
                    Button {
                        if currentIndex < chars.count - 1 {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            currentIndex += 1
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Text("TYPE THIS ON YOUR 3DS")
                                .font(.caption2.bold())
                                .foregroundColor(.secondary)

                            if !chars.isEmpty {
                                Text(String(chars[min(currentIndex, chars.count - 1)]))
                                    .font(.system(size: 84, weight: .heavy, design: .monospaced))
                                    .foregroundColor(PMDTheme.gold(scheme))
                            }

                            Text("Tap card to advance →")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .pmdCard()
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)

                    // Full grid with active character highlighted
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: chars.count == 34 ? 17 : groupSize * 3), spacing: 6) {
                            ForEach(0..<chars.count, id: \.self) { idx in
                                Text(String(chars[idx]))
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .frame(maxWidth: .infinity, minHeight: 28)
                                    .background(idx == currentIndex ? PMDTheme.gold(scheme) : (idx < currentIndex ? Color.green.opacity(0.2) : PMDTheme.cardBackground(scheme)))
                                    .foregroundColor(idx == currentIndex ? .black : .primary)
                                    .cornerRadius(5)
                                    .onTapGesture {
                                        currentIndex = idx
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Bottom controls
                    HStack(spacing: 14) {
                        Button {
                            if currentIndex > 0 { currentIndex -= 1 }
                        } label: {
                            Label("Prev", systemImage: "chevron.left")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(currentIndex == 0)

                        Button {
                            currentIndex = min(currentIndex + groupSize, chars.count - 1)
                        } label: {
                            Label("Next Block", systemImage: "forward.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(currentIndex >= chars.count - 1)

                        Button {
                            if currentIndex < chars.count - 1 {
                                currentIndex += 1
                            } else {
                                dismiss()
                            }
                        } label: {
                            Label(currentIndex >= chars.count - 1 ? "Done" : "Next", systemImage: "chevron.right")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
                .padding(.top)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Searchable Picker for Pokémon & Items
struct SearchableNamedPicker: View {
    let title: String
    let items: [NamedID]
    @Binding var selection: NamedID
    @State private var searchText: String = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [NamedID] {
        if searchText.isEmpty { return items }
        return items.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List(filtered) { item in
            Button {
                selection = item
                dismiss()
            } label: {
                HStack {
                    Text(item.name)
                        .foregroundColor(.primary)
                    Spacer()
                    if item.id == selection.id {
                        Image(systemName: "checkmark")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search \(title)...")
        .navigationTitle(title)
    }
}

// MARK: - Searchable Picker for Dungeons
struct SearchableDungeonPicker: View {
    let dungeons: [DungeonInfo]
    @Binding var selection: DungeonInfo
    @State private var searchText: String = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [DungeonInfo] {
        if searchText.isEmpty { return dungeons }
        return dungeons.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List(filtered) { d in
            Button {
                selection = d
                dismiss()
            } label: {
                HStack {
                    VStack(alignment: .leading) {
                        Text(d.name)
                            .foregroundColor(.primary)
                        Text("Max Floor: B\(d.maxFloor)F")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if d.id == selection.id {
                        Image(systemName: "checkmark")
                            .foregroundColor(.accentColor)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search Dungeons...")
        .navigationTitle("Select Dungeon")
    }
}
