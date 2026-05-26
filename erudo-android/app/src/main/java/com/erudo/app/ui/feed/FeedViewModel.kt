package com.erudo.app.ui.feed

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.model.FeedbackCategory
import com.erudo.app.data.repo.CardRepository
import com.erudo.app.domain.XPService
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

class FeedViewModel(
    private val cardRepo: CardRepository,
    private val xpService: XPService,
) : ViewModel() {

    val cards: StateFlow<List<CardEntity>> = cardRepo.observeAll()
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    fun onCardVisible(card: CardEntity) {
        viewModelScope.launch { xpService.recordSeen(card) }
    }

    fun toggleLike(card: CardEntity) {
        viewModelScope.launch {
            cardRepo.update(card.copy(isLiked = !card.isLiked))
        }
    }

    fun toggleSave(card: CardEntity) {
        viewModelScope.launch {
            val now = System.currentTimeMillis()
            if (card.isSaved) {
                cardRepo.update(card.copy(isSaved = false, savedAt = null))
            } else {
                cardRepo.update(card.copy(isSaved = true, savedAt = now))
                xpService.recordSave()
            }
        }
    }

    fun openDeepDive(card: CardEntity) {
        viewModelScope.launch { xpService.recordDeepDiveOpen(card) }
    }

    fun submitFeedback(card: CardEntity, category: FeedbackCategory) {
        viewModelScope.launch { cardRepo.recordFeedback(card.id, category) }
    }
}
