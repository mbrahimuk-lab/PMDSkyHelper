import SwiftUI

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
