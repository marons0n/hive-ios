import SwiftUI
import PhotosUI

struct CreateListingView: View {
    @State private var vm = CreateListingViewModel()
    @State private var categories: [AppCategory] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            ProgressStepBar(current: vm.step, total: 4)
                .padding(.horizontal, HiveSpacing.lg)
                .padding(.vertical, HiveSpacing.md)

            TabView(selection: $vm.step) {
                CLInfoStep(vm: vm, categories: categories).tag(0)
                CLTypeStep(vm: vm).tag(1)
                CLPricingStep(vm: vm, categories: categories).tag(2)
                CLPhotosStep(vm: vm).tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: vm.step)

            Divider()
            HStack(spacing: HiveSpacing.sm) {
                if vm.step > 0 {
                    Button("Back") { vm.back() }
                        .buttonStyle(HiveSecondaryButtonStyle())
                }
                Button(vm.step == 3 ? "Post Listing" : "Next") {
                    if vm.step == 3 {
                        Task { await vm.submit(categories: categories) }
                    } else {
                        vm.step += 1
                    }
                }
                .buttonStyle(HivePrimaryButtonStyle(isEnabled: vm.canAdvance && !vm.isLoading))
                .disabled(!vm.canAdvance || vm.isLoading)
                .overlay(vm.isLoading ? ProgressView().tint(.black) : nil)
            }
            .padding(HiveSpacing.md)
        }
        .navigationTitle("New Listing")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.hiveBackground)
        .hiveToast($vm.error)
        .onChange(of: vm.didPost) {
            if vm.didPost { dismiss() }
        }
        .task {
            do {
                categories = try await APIClient.shared.get(Endpoint.categories)
            } catch {}
        }
    }
}

// MARK: - Steps

struct CLInfoStep: View {
    @Bindable var vm: CreateListingViewModel
    let categories: [AppCategory]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.md) {
                Text("What are you listing?")
                    .font(.hiveH3)

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Title").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                    HiveTextField(placeholder: "e.g. MacBook Pro 2023", text: $vm.title)
                    Text("\(vm.title.count)/100").font(.hiveCaption).foregroundStyle(Color.hiveTextMuted)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Description").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                    TextEditor(text: $vm.descriptionText)
                        .font(.hiveBody)
                        .frame(minHeight: 100)
                        .padding(HiveSpacing.sm)
                        .background(Color.hiveSurface)
                        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
                        .overlay(RoundedRectangle(cornerRadius: HiveRadius.md).stroke(Color.hiveBorder))
                }

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Categories").font(.hiveCaptionSemibold).foregroundStyle(Color.hiveTextMuted)
                    FlowLayout(spacing: 8) {
                        ForEach(categories) { cat in
                            HivePillButton(
                                title: cat.name,
                                isSelected: vm.selectedCategoryIds.contains(cat.id)
                            ) {
                                if vm.selectedCategoryIds.contains(cat.id) {
                                    vm.selectedCategoryIds.remove(cat.id)
                                } else {
                                    vm.selectedCategoryIds.insert(cat.id)
                                }
                            }
                        }
                    }
                }
            }
            .padding(HiveSpacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct CLTypeStep: View {
    @Bindable var vm: CreateListingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                Text("Listing type")
                    .font(.hiveH3)

                VStack(spacing: HiveSpacing.sm) {
                    TypeOptionRow(title: "Item", subtitle: "Physical product you're selling", icon: "shippingbox", isSelected: vm.listingType == "item") {
                        vm.listingType = "item"
                    }
                    TypeOptionRow(title: "Service", subtitle: "Service you're offering", icon: "person.fill.checkmark", isSelected: vm.listingType == "service") {
                        vm.listingType = "service"
                    }
                }

                Text("How do you want to sell?")
                    .font(.hiveH3)

                VStack(spacing: HiveSpacing.sm) {
                    ToggleOptionRow(title: "For Sale", subtitle: "Set a price", icon: "dollarsign.circle", isOn: $vm.forSale)
                    ToggleOptionRow(title: "Open to Trade", subtitle: "Trade for other items/services", icon: "arrow.2.circlepath", isOn: $vm.forTrade)
                }
            }
            .padding(HiveSpacing.md)
        }
    }
}

struct CLPricingStep: View {
    @Bindable var vm: CreateListingViewModel
    let categories: [AppCategory]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.lg) {
                if vm.forSale {
                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("Set your price")
                            .font(.hiveH3)
                        HiveTextField(
                            placeholder: "Price (USD)",
                            text: $vm.priceText,
                            keyboardType: .decimalPad
                        )
                    }
                }

                if vm.forTrade {
                    VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                        Text("What would you trade for?")
                            .font(.hiveH3)
                        Text("Select categories you'd accept in trade")
                            .font(.hiveSmall)
                            .foregroundStyle(Color.hiveTextMuted)
                        FlowLayout(spacing: 8) {
                            ForEach(categories) { cat in
                                HivePillButton(
                                    title: cat.name,
                                    isSelected: vm.tradeCategoryIds.contains(cat.id)
                                ) {
                                    if vm.tradeCategoryIds.contains(cat.id) {
                                        vm.tradeCategoryIds.remove(cat.id)
                                    } else {
                                        vm.tradeCategoryIds.insert(cat.id)
                                    }
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: HiveSpacing.sm) {
                    Text("Condition")
                        .font(.hiveH3)
                    Picker("Condition", selection: $vm.condition) {
                        Text("New").tag("new")
                        Text("Like New").tag("like_new")
                        Text("Good").tag("good")
                        Text("Fair").tag("fair")
                        Text("Poor").tag("poor")
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding(HiveSpacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

struct CLPhotosStep: View {
    @Bindable var vm: CreateListingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HiveSpacing.md) {
                Text("Add Photos")
                    .font(.hiveH3)
                Text("Add up to 10 photos. The first photo will be the cover.")
                    .font(.hiveSmall)
                    .foregroundStyle(Color.hiveTextMuted)

                PhotosPicker(
                    selection: $vm.pickerItems,
                    maxSelectionCount: 10,
                    matching: .images
                ) {
                    HStack {
                        Image(systemName: "photo.badge.plus")
                        Text("Select Photos")
                    }
                    .font(.hiveBodySemibold)
                    .foregroundStyle(Color.hiveAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .overlay(
                        RoundedRectangle(cornerRadius: HiveRadius.pill)
                            .stroke(Color.hiveAccent, lineWidth: 1.5)
                    )
                }
                .onChange(of: vm.pickerItems) { vm.loadPhotos(from: vm.pickerItems) }

                if !vm.selectedImages.isEmpty {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                        ForEach(vm.selectedImages.indices, id: \.self) { i in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: vm.selectedImages[i])
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: HiveRadius.sm))

                                Button { vm.removePhoto(at: i) } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.white)
                                        .background(Color.black.opacity(0.4), in: Circle())
                                }
                                .padding(4)
                            }
                        }
                    }
                }
            }
            .padding(HiveSpacing.md)
        }
    }
}

// MARK: - Helper Views

struct TypeOptionRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: HiveSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(isSelected ? Color.hiveAccent : Color.hiveTextMuted)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.hiveBodySemibold)
                    Text(subtitle).font(.hiveCaption).foregroundStyle(Color.hiveTextMuted)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.hiveAccent : Color.hiveBorder)
            }
            .padding(HiveSpacing.md)
            .background(Color.hiveSurface)
            .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: HiveRadius.md)
                    .stroke(isSelected ? Color.hiveAccent : Color.hiveBorder, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ToggleOptionRow: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: HiveSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(isOn ? Color.hiveAccent : Color.hiveTextMuted)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.hiveBodySemibold)
                Text(subtitle).font(.hiveCaption).foregroundStyle(Color.hiveTextMuted)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(Color.hiveAccent)
        }
        .padding(HiveSpacing.md)
        .background(Color.hiveSurface)
        .clipShape(RoundedRectangle(cornerRadius: HiveRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: HiveRadius.md)
                .stroke(Color.hiveBorder, lineWidth: 1)
        )
    }
}

/// Simple flow layout for category pills
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.map { $0.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0 }.reduce(0) { $0 + $1 + spacing }
        return CGSize(width: proposal.width ?? 0, height: max(0, height - spacing))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: ProposedViewSize(width: bounds.width, height: nil), subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var rowWidth: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth && !rows[rows.count - 1].isEmpty {
                rows.append([])
                rowWidth = 0
            }
            rows[rows.count - 1].append(subview)
            rowWidth += size.width + spacing
        }
        return rows
    }
}
