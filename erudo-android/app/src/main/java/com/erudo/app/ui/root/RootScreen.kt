package com.erudo.app.ui.root

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.systemBarsPadding
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalView
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.model.FeedbackCategory
import com.erudo.app.domain.Haptics
import com.erudo.app.ui.appViewModel
import com.erudo.app.ui.deepdive.DeepDiveSheet
import com.erudo.app.ui.feed.ActionRow
import com.erudo.app.ui.feed.FeedScreen
import com.erudo.app.ui.feed.FeedViewModel
import com.erudo.app.ui.feedback.FeedbackSheet
import com.erudo.app.ui.profile.ProfileScreen
import com.erudo.app.ui.theme.Paper
import kotlinx.coroutines.launch

@Composable
fun RootScreen() {
    val sections = remember { listOf("FEED", "PROFILE") }
    val pagerState = rememberPagerState(pageCount = { sections.size })
    val scope = rememberCoroutineScope()
    val view = LocalView.current

    var currentCard by remember { mutableStateOf<CardEntity?>(null) }
    var deepDiveCard by remember { mutableStateOf<CardEntity?>(null) }
    var feedbackCard by remember { mutableStateOf<CardEntity?>(null) }
    val feedViewModel: FeedViewModel = appViewModel { c -> FeedViewModel(c.cardRepository, c.xpService) }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(Paper)
            .systemBarsPadding(),
    ) {
        Column(modifier = Modifier.fillMaxSize()) {
            TopIndicator(
                sections = sections,
                selectedIndex = pagerState.currentPage,
                onSelect = { idx -> scope.launch { pagerState.animateScrollToPage(idx) } },
            )
            HorizontalPager(
                state = pagerState,
                modifier = Modifier.fillMaxSize(),
            ) { page ->
                when (page) {
                    0 -> FeedScreen(
                        onCurrentCardChange = { currentCard = it },
                        onFeedback = { feedbackCard = it },
                        viewModel = feedViewModel,
                    )
                    1 -> ProfileScreen()
                }
            }
        }

        if (pagerState.currentPage == 0) {
            currentCard?.let { card ->
                ActionRow(
                    card = card,
                    onSaveToggle = {
                        Haptics.success(view)
                        feedViewModel.toggleSave(card)
                    },
                    onDeeper = {
                        feedViewModel.openDeepDive(card)
                        deepDiveCard = card
                    },
                    onSkip = { /* TODO advance pager */ },
                    onLikeToggle = { feedViewModel.toggleLike(card) },
                    onShare = { /* placeholder */ },
                    modifier = Modifier.align(Alignment.BottomCenter),
                )
            }
        }
    }

    deepDiveCard?.let { card ->
        DeepDiveSheet(card = card, onDismiss = { deepDiveCard = null })
    }
    feedbackCard?.let { card ->
        FeedbackSheet(
            onSelect = { category: FeedbackCategory ->
                feedViewModel.submitFeedback(card, category)
                feedbackCard = null
            },
            onDismiss = { feedbackCard = null },
        )
    }
}
