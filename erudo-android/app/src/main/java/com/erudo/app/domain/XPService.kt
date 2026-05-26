package com.erudo.app.domain

import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.entity.UserStatsEntity
import com.erudo.app.data.repo.CardRepository
import com.erudo.app.data.repo.StatsRepository
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

class XPService(
    private val statsRepo: StatsRepository,
    private val cardRepo: CardRepository,
) {
    suspend fun ensureStats(): UserStatsEntity = statsRepo.get()

    suspend fun recordSeen(card: CardEntity) {
        if (card.seenAt != null) return
        val now = System.currentTimeMillis()
        cardRepo.update(card.copy(seenAt = now))
        val stats = ensureStats()
        statsRepo.upsert(tickStreak(stats.copy(totalXp = stats.totalXp + 1), now))
    }

    suspend fun recordSave() {
        val stats = ensureStats()
        statsRepo.upsert(stats.copy(totalXp = stats.totalXp + 3))
    }

    suspend fun recordDeepDiveOpen(card: CardEntity) {
        if (card.deepDiveOpenedAt != null) return
        val now = System.currentTimeMillis()
        cardRepo.update(card.copy(deepDiveOpenedAt = now))
        val stats = ensureStats()
        statsRepo.upsert(stats.copy(totalXp = stats.totalXp + 5))
    }

    private fun tickStreak(stats: UserStatsEntity, nowMillis: Long): UserStatsEntity {
        val zone = ZoneId.systemDefault()
        val today = Instant.ofEpochMilli(nowMillis).atZone(zone).toLocalDate()
        val last = stats.lastReadDate?.let { Instant.ofEpochMilli(it).atZone(zone).toLocalDate() }

        val newCurrent = when {
            last == null -> 1
            last == today -> return stats
            last == today.minusDays(1) -> stats.currentStreak + 1
            else -> 1
        }
        val todayMillis = today.atStartOfDay(zone).toInstant().toEpochMilli()
        return stats.copy(
            currentStreak = newCurrent,
            longestStreak = maxOf(stats.longestStreak, newCurrent),
            lastReadDate = todayMillis,
        )
    }
}
