package com.erudo.app.ui.profile

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.ui.common.Tag
import com.erudo.app.ui.theme.BrandRed
import com.erudo.app.ui.theme.Ink
import com.erudo.app.ui.theme.InkFaint
import com.erudo.app.ui.theme.InkMuted
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.format.DateTimeFormatter

private const val WEEKS = 52
private val CELL_SIZE = 11.dp
private val CELL_GAP = 3.dp

@Composable
fun ContributionGrid(cards: List<CardEntity>) {
    val today = remember { LocalDate.now() }
    val columns = remember(today) { buildColumns(today) }
    val dailyCounts = remember(cards) { dailyCounts(cards) }
    var selection by remember { mutableStateOf<Pair<LocalDate, Int>?>(null) }

    val listState = rememberLazyListState()
    LaunchedEffect(Unit) { listState.scrollToItem((WEEKS - 1).coerceAtLeast(0)) }

    Column(verticalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
        Tag(text = "ACTIVITY")

        LazyRow(
            state = listState,
            horizontalArrangement = Arrangement.spacedBy(CELL_GAP),
            modifier = Modifier.fillMaxWidth(),
        ) {
            items(count = columns.size) { idx ->
                Column(verticalArrangement = Arrangement.spacedBy(CELL_GAP)) {
                    columns[idx].forEach { date ->
                        Cell(
                            date = date,
                            count = dailyCounts[date] ?: 0,
                            isFuture = date.isAfter(today),
                            isSelected = selection?.first == date,
                            onTap = {
                                if (!date.isAfter(today)) {
                                    selection = date to (dailyCounts[date] ?: 0)
                                }
                            },
                        )
                    }
                }
            }
        }

        val label = selection?.let { (d, c) ->
            "${d.format(DATE_FORMATTER)} · $c card${if (c == 1) "" else "s"} read"
        } ?: "Tap a square to see that day's reading."
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall,
            color = InkMuted,
        )
    }
}

@Composable
private fun Cell(
    date: LocalDate,
    count: Int,
    isFuture: Boolean,
    isSelected: Boolean,
    onTap: () -> Unit,
) {
    val fillColor by animateColorAsState(
        targetValue = if (isFuture) Color.Transparent else BrandRed.copy(alpha = opacityFor(count)),
        label = "cellFill",
    )
    Box(
        modifier = Modifier
            .size(CELL_SIZE)
            .clip(RoundedCornerShape(2.5.dp))
            .background(fillColor)
            .border(
                width = if (isSelected) 1.dp else 0.5.dp,
                color = if (isSelected) Ink else InkFaint.copy(alpha = 0.25f),
                shape = RoundedCornerShape(2.5.dp),
            )
            .clickable(onClick = onTap)
    )
}

private fun opacityFor(count: Int): Float = when {
    count == 0 -> 0.10f
    count <= 2 -> 0.30f
    count <= 5 -> 0.55f
    count <= 10 -> 0.80f
    else -> 1.0f
}

private fun buildColumns(today: LocalDate): List<List<LocalDate>> {
    val daysSinceSunday = today.dayOfWeek.value % 7
    val thisWeekSunday = today.minusDays(daysSinceSunday.toLong())
    val firstSunday = thisWeekSunday.minusDays(((WEEKS - 1) * 7).toLong())
    return (0 until WEEKS).map { w ->
        (0 until 7).map { d -> firstSunday.plusDays((w * 7 + d).toLong()) }
    }
}

private fun dailyCounts(cards: List<CardEntity>): Map<LocalDate, Int> {
    val zone = ZoneId.systemDefault()
    val counts = HashMap<LocalDate, Int>()
    for (card in cards) {
        val seen = card.seenAt ?: continue
        val day = Instant.ofEpochMilli(seen).atZone(zone).toLocalDate()
        counts[day] = (counts[day] ?: 0) + 1
    }
    return counts
}

private val DATE_FORMATTER: DateTimeFormatter = DateTimeFormatter.ofPattern("MMM d, yyyy")
