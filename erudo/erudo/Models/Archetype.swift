import Foundation

enum Archetype: String, Codable, CaseIterable, Identifiable {
    case counterintuitive       = "COUNTERINTUITIVE"
    case hiddenAssumption       = "HIDDEN ASSUMPTION"
    case unexpectedConnection   = "UNEXPECTED CONNECTION"
    case historicalAntecedent   = "HISTORICAL ANTECEDENT"
    case scaleShift             = "SCALE SHIFT"
    case mechanismExplainer     = "MECHANISM EXPLAINER"

    var id: String { rawValue }
    var label: String { rawValue }
}
