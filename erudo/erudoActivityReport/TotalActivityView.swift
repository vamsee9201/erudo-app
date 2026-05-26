import SwiftUI

struct TotalActivityView: View {
    let totalActivity: TimeInterval

    var body: some View {
        Text(format(seconds: totalActivity))
            .font(.system(.title3, design: .serif, weight: .regular))
            .foregroundStyle(Color(red: 0.48, green: 0.44, blue: 0.40)) // matches main app's inkMuted
    }

    private func format(seconds: TimeInterval) -> String {
        let total = Int(seconds)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

#Preview {
    TotalActivityView(totalActivity: 4_980)
}
