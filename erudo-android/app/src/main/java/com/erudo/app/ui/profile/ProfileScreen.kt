package com.erudo.app.ui.profile

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.KeyboardArrowRight
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.erudo.app.data.model.Rank
import com.erudo.app.data.model.progressToNext
import com.erudo.app.ui.appViewModel
import com.erudo.app.ui.common.Tag
import com.erudo.app.ui.saved.SavedScreen
import com.erudo.app.ui.theme.BrandRed
import com.erudo.app.ui.theme.Ink
import com.erudo.app.ui.theme.InkFaint
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper

@Composable
fun ProfileScreen(
    viewModel: ProfileViewModel = appViewModel { c ->
        ProfileViewModel(c.statsRepository, c.cardRepository, c.xpService)
    },
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    var showSaved by remember { mutableStateOf(false) }
    val rank = Rank.fromXp(state.stats.totalXp)

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(Paper)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 28.dp)
            .padding(top = 24.dp, bottom = 48.dp),
        verticalArrangement = Arrangement.spacedBy(28.dp),
    ) {
        RankSection(totalXp = state.stats.totalXp, rank = rank)
        SavedRow(count = state.cardsSaved, onClick = { showSaved = true })
        StreakLine(current = state.stats.currentStreak, longest = state.stats.longestStreak)
        ContributionGrid(cards = state.cards)
        StatGrid(
            cardsRead = state.cardsRead,
            cardsSaved = state.cardsSaved,
            deepDives = state.deepDivesOpened,
            longestStreak = state.stats.longestStreak,
        )
    }

    if (showSaved) {
        SavedScreen(onDismiss = { showSaved = false })
    }
}

@Composable
private fun RankSection(totalXp: Int, rank: Rank) {
    Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
        Tag(text = "RANK")
        Text(
            text = rank.label,
            style = MaterialTheme.typography.displayLarge,
            color = MaterialTheme.colorScheme.onBackground,
        )
        XpBar(rank = rank, totalXp = totalXp)
    }
}

@Composable
private fun XpBar(rank: Rank, totalXp: Int) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(5.dp)
                .clip(CircleShape)
                .background(InkFaint.copy(alpha = 0.3f))
        ) {
            Box(
                modifier = Modifier
                    .fillMaxWidth(rank.progressToNext(totalXp))
                    .height(5.dp)
                    .clip(CircleShape)
                    .background(BrandRed)
            )
        }
        val next = rank.nextRankXp
        val description = if (next != null) {
            "$totalXp XP   →  $next for ${Rank.fromXp(next).label}"
        } else {
            "$totalXp XP   ·  max rank"
        }
        Text(
            text = description,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onBackground,
        )
    }
}

@Composable
private fun SavedRow(count: Int, onClick: () -> Unit) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(12.dp))
            .background(Ink.copy(alpha = 0.03f))
            .clickable(onClick = onClick)
            .padding(horizontal = 16.dp, vertical = 14.dp),
    ) {
        Tag(text = "SAVED", modifier = Modifier.weight(1f))
        Text(
            text = "$count card${if (count == 1) "" else "s"}",
            style = MaterialTheme.typography.bodySmall,
            color = InkMuted,
        )
        Spacer(Modifier.height(0.dp))
        Icon(
            imageVector = Icons.AutoMirrored.Outlined.KeyboardArrowRight,
            contentDescription = null,
            tint = InkMuted,
        )
    }
}

@Composable
private fun StreakLine(current: Int, longest: Int) {
    Text(
        text = "Current streak: $current day${if (current == 1) "" else "s"} · Longest $longest",
        style = MaterialTheme.typography.bodyMedium,
        color = InkMuted,
    )
}

@Composable
private fun StatGrid(cardsRead: Int, cardsSaved: Int, deepDives: Int, longestStreak: Int) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            StatTile(label = "CARDS READ", value = cardsRead.toString(), modifier = Modifier.weight(1f))
            StatTile(label = "CARDS SAVED", value = cardsSaved.toString(), modifier = Modifier.weight(1f))
        }
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            StatTile(label = "DEEP DIVES", value = deepDives.toString(), modifier = Modifier.weight(1f))
            StatTile(label = "LONGEST STREAK", value = longestStreak.toString(), modifier = Modifier.weight(1f))
        }
    }
}

@Composable
private fun StatTile(label: String, value: String, modifier: Modifier = Modifier) {
    Column(
        verticalArrangement = Arrangement.spacedBy(8.dp),
        modifier = modifier
            .clip(RoundedCornerShape(12.dp))
            .background(Ink.copy(alpha = 0.03f))
            .padding(16.dp),
    ) {
        Tag(text = label)
        Text(
            text = value,
            style = MaterialTheme.typography.titleLarge,
            color = MaterialTheme.colorScheme.onBackground,
        )
    }
}
