import SwiftUI

extension Color {
    static let paper        = Color(red: 0xFA / 255.0, green: 0xF7 / 255.0, blue: 0xF2 / 255.0)
    static let ink          = Color(red: 0x1F / 255.0, green: 0x1A / 255.0, blue: 0x14 / 255.0)
    static let inkMuted     = Color(red: 0x7A / 255.0, green: 0x70 / 255.0, blue: 0x66 / 255.0)
    static let inkFaint     = Color(red: 0xBE / 255.0, green: 0xB5 / 255.0, blue: 0xA8 / 255.0)
    static let brandRed     = Color(red: 0xFF / 255.0, green: 0x3B / 255.0, blue: 0x30 / 255.0)
    static let paperShadow  = Color(red: 0x1F / 255.0, green: 0x1A / 255.0, blue: 0x14 / 255.0).opacity(0.04)
}

extension Font {
    static func erudoArchetype() -> Font {
        .system(.caption2, design: .default, weight: .semibold)
    }

    static func erudoHeadline() -> Font {
        .system(.title, design: .serif, weight: .regular)
    }

    static func erudoBody() -> Font {
        .system(.body, design: .serif, weight: .regular)
    }

    static func erudoSources() -> Font {
        .system(.footnote, design: .serif, weight: .regular).italic()
    }

    static func erudoDeepDiveHeadline() -> Font {
        .system(.largeTitle, design: .serif, weight: .regular)
    }
}

struct ArchetypeTagStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.erudoArchetype())
            .tracking(2.4)
            .textCase(.uppercase)
            .foregroundStyle(Color.inkMuted)
    }
}

extension View {
    func archetypeTagStyle() -> some View {
        modifier(ArchetypeTagStyle())
    }
}
