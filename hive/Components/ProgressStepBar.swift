import SwiftUI

struct ProgressStepBar: View {
    let current: Int    // 0-based
    let total: Int

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(current + 1) / Double(total)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.hiveBorder)
                    .frame(height: 4)
                Capsule()
                    .fill(Color.hiveAccent)
                    .frame(width: geo.size.width * progress, height: 4)
                    .animation(.easeInOut(duration: 0.3), value: current)
            }
        }
        .frame(height: 4)
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressStepBar(current: 0, total: 4)
        ProgressStepBar(current: 1, total: 4)
        ProgressStepBar(current: 3, total: 4)
    }
    .padding()
}
