import SwiftUI

struct CategoryPillRow: View {
    let categories: [AppCategory]
    let selectedIds: Set<Int>
    let onToggle: (Int) -> Void
    let onClear: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: HiveSpacing.sm) {
                if !selectedIds.isEmpty {
                    Button("Clear") { onClear() }
                        .font(.hiveSmall)
                        .foregroundStyle(Color.hiveError)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Color.hiveError.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.pill))
                        .buttonStyle(.plain)
                }
                ForEach(categories) { category in
                    HivePillButton(
                        title: category.name,
                        isSelected: selectedIds.contains(category.id)
                    ) {
                        onToggle(category.id)
                    }
                }
            }
            .padding(.horizontal, HiveSpacing.md)
            .padding(.vertical, HiveSpacing.sm)
        }
    }
}
