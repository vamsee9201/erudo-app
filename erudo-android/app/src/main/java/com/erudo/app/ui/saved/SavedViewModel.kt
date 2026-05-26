package com.erudo.app.ui.saved

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.repo.CardRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn

class SavedViewModel(cardRepo: CardRepository) : ViewModel() {
    val saved: StateFlow<List<CardEntity>> = cardRepo.observeSaved()
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())
}
