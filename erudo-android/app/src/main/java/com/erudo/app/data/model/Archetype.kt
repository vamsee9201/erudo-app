package com.erudo.app.data.model

enum class Archetype(val label: String) {
    COUNTERINTUITIVE("COUNTERINTUITIVE"),
    HIDDEN_ASSUMPTION("HIDDEN ASSUMPTION"),
    UNEXPECTED_CONNECTION("UNEXPECTED CONNECTION"),
    HISTORICAL_ANTECEDENT("HISTORICAL ANTECEDENT"),
    SCALE_SHIFT("SCALE SHIFT"),
    MECHANISM_EXPLAINER("MECHANISM EXPLAINER");

    companion object {
        fun fromRaw(raw: String): Archetype =
            entries.firstOrNull { it.label.equals(raw, ignoreCase = true) } ?: COUNTERINTUITIVE
    }
}
