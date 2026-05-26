package com.erudo.app.data.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "interests")
data class InterestEntity(
    @PrimaryKey val id: String,
    val archetypeRaw: String,
    val topicTags: List<String>,
    val cardId: String,
    val recordedAt: Long,
)
