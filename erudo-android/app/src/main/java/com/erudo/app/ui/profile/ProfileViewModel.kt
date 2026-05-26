package com.erudo.app.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.entity.UserStatsEntity
import com.erudo.app.data.repo.CardRepository
import com.erudo.app.data.repo.StatsRepository
import com.erudo.app.domain.XPService
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class ProfileUiState(
    val stats: UserStatsEntity = UserStatsEntity(UserStatsEntity.SINGLETON_ID),
    val cards: List<CardEntity> = emptyList(),
) {
    val cardsRead: Int get() = cards.count { it.seenAt != null }
    val cardsSaved: Int get() = cards.count { it.isSaved }
    val deepDivesOpened: Int get() = cards.count { it.deepDiveOpenedAt != null }
}

class ProfileViewModel(
    statsRepo: StatsRepository,
    cardRepo: CardRepository,
    private val xpService: XPService,
) : ViewModel() {

    val state: StateFlow<ProfileUiState> =
        combine(statsRepo.observe(), cardRepo.observeAll()) { stats, cards ->
            ProfileUiState(stats = stats, cards = cards)
        }.stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), ProfileUiState())

    init {
        viewModelScope.launch { xpService.ensureStats() }
    }
}
