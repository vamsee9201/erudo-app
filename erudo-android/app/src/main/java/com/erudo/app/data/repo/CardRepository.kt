package com.erudo.app.data.repo

import com.erudo.app.data.db.CardDao
import com.erudo.app.data.db.FeedbackDao
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.entity.FeedbackEntity
import com.erudo.app.data.model.FeedbackCategory
import kotlinx.coroutines.flow.Flow
import java.util.UUID

class CardRepository(
    private val cardDao: CardDao,
    private val feedbackDao: FeedbackDao,
) {
    fun observeAll(): Flow<List<CardEntity>> = cardDao.observeAll()
    fun observeSaved(): Flow<List<CardEntity>> = cardDao.observeSaved()

    suspend fun update(card: CardEntity) = cardDao.update(card)
    suspend fun getById(id: String): CardEntity? = cardDao.getById(id)

    suspend fun recordFeedback(cardId: String, category: FeedbackCategory) {
        feedbackDao.insert(
            FeedbackEntity(
                id = UUID.randomUUID().toString(),
                cardId = cardId,
                categoryRaw = category.label,
                recordedAt = System.currentTimeMillis(),
            )
        )
    }
}
