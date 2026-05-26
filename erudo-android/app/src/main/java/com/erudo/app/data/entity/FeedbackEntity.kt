package com.erudo.app.data.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "feedback")
data class FeedbackEntity(
    @PrimaryKey val id: String,
    val cardId: String,
    val categoryRaw: String,
    val recordedAt: Long,
)
