package com.erudo.app.data.seed

import kotlinx.serialization.Serializable

@Serializable
data class SeedFile(
    val version: Int,
    val cards: List<SeedCardDto>,
)

@Serializable
data class SeedCardDto(
    val order: Int,
    val archetype: String,
    val headline: String,
    val bodyParagraphs: List<String>,
    val sourcesText: String,
    val topicTags: List<String>,
    val deepDiveBodyParagraphs: List<String>? = null,
)
