package com.erudo.app.data.seed

import android.content.Context
import android.util.Log
import com.erudo.app.data.db.CardDao
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.prefs.SeedPrefs
import kotlinx.serialization.json.Json
import java.util.UUID
import kotlin.random.Random

private const val TAG = "SeedService"

class SeedService(
    private val context: Context,
    private val cardDao: CardDao,
    private val seedPrefs: SeedPrefs,
) {
    private val json = Json { ignoreUnknownKeys = true }

    suspend fun seedIfNeeded() {
        val payload = runCatching {
            val raw = context.assets.open("seed_cards.json").bufferedReader().use { it.readText() }
            json.decodeFromString(SeedFile.serializer(), raw)
        }.getOrElse {
            Log.e(TAG, "Failed to load seed_cards.json", it)
            return
        }

        val storedVersion = seedPrefs.getSeedVersion()
        val existing = cardDao.getAll()
        val shouldReseed = existing.isEmpty() || payload.version > storedVersion
        if (!shouldReseed) return

        val preserved = existing.associate {
            it.order to PreservedState(it.isSaved, it.savedAt, it.isLiked)
        }

        if (existing.isNotEmpty()) cardDao.deleteAll()
        cardDao.insertAll(payload.cards.map { it.toEntity(preserved[it.order]) })
        seedPrefs.setSeedVersion(payload.version)
        Log.i(TAG, "Seeded ${payload.cards.size} cards at version ${payload.version}")
    }

    private data class PreservedState(
        val isSaved: Boolean,
        val savedAt: Long?,
        val isLiked: Boolean,
    )

    private fun SeedCardDto.toEntity(prev: PreservedState?) = CardEntity(
        id = UUID.randomUUID().toString(),
        order = order,
        archetypeRaw = archetype,
        headline = headline,
        bodyParagraphs = bodyParagraphs,
        sourcesText = sourcesText,
        topicTags = topicTags,
        deepDiveBodyParagraphs = deepDiveBodyParagraphs,
        isSaved = prev?.isSaved ?: false,
        savedAt = prev?.savedAt,
        isLiked = prev?.isLiked ?: false,
        likeCount = Random.nextInt(1, 11),
    )
}
