package com.erudo.app.ui.feed

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.pager.VerticalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.ui.appViewModel
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper
import kotlinx.coroutines.flow.distinctUntilChanged

@Composable
fun FeedScreen(
    onCurrentCardChange: (CardEntity?) -> Unit,
    onFeedback: (CardEntity) -> Unit,
    viewModel: FeedViewModel = appViewModel { c -> FeedViewModel(c.cardRepository, c.xpService) },
) {
    val cards by viewModel.cards.collectAsStateWithLifecycle()
    val pagerState = rememberPagerState(pageCount = { cards.size })

    LaunchedEffect(cards, pagerState) {
        snapshotFlow { pagerState.currentPage }
            .distinctUntilChanged()
            .collect { page ->
                val card = cards.getOrNull(page)
                onCurrentCardChange(card)
                card?.let { viewModel.onCardVisible(it) }
            }
    }

    Box(modifier = Modifier.fillMaxSize().background(Paper)) {
        if (cards.isEmpty()) {
            Text(
                text = "No cards yet.\nThe seed file may be missing or malformed.",
                color = InkMuted,
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.align(Alignment.Center),
            )
        } else {
            VerticalPager(
                state = pagerState,
                modifier = Modifier.fillMaxSize(),
            ) { page ->
                val card = cards[page]
                CardView(
                    card = card,
                    onFeedback = { onFeedback(card) },
                    onLike = { viewModel.toggleLike(card) },
                )
            }
        }
    }
}
