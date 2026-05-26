package com.erudo.app.data.model

enum class Rank(val label: String, val minXp: Int, val nextRankXp: Int?) {
    READER("Reader", 0, 100),
    STUDENT("Student", 100, 500),
    SCHOLAR("Scholar", 500, 2000),
    POLYMATH("Polymath", 2000, null);

    companion object {
        fun fromXp(xp: Int): Rank = when {
            xp < 100 -> READER
            xp < 500 -> STUDENT
            xp < 2000 -> SCHOLAR
            else -> POLYMATH
        }
    }
}

fun Rank.progressToNext(currentXp: Int): Float {
    val next = nextRankXp ?: return 1f
    val span = (next - minXp).toFloat()
    val progress = (currentXp - minXp).toFloat()
    return (progress / span).coerceIn(0f, 1f)
}
