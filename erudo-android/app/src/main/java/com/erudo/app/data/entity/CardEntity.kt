package com.erudo.app.data.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "cards")
data class CardEntity(
    @PrimaryKey val id: String,
    val order: Int,
    val archetypeRaw: String,
    val headline: String,
    val bodyParagraphs: List<String>,
    val sourcesText: String,
    val topicTags: List<String>,
    val deepDiveBodyParagraphs: List<String>?,
    val isSaved: Boolean = false,
    val savedAt: Long? = null,
    val seenAt: Long? = null,
    val deepDiveOpenedAt: Long? = null,
    val isLiked: Boolean = false,
    val likeCount: Int = 0,
) {
    val hasDeepDive: Boolean
        get() = !deepDiveBodyParagraphs.isNullOrEmpty()
}
