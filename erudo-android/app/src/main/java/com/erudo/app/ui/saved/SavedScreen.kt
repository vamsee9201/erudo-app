package com.erudo.app.ui.saved

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.model.Archetype
import com.erudo.app.ui.appViewModel
import com.erudo.app.ui.common.Tag
import com.erudo.app.ui.deepdive.DeepDiveSheet
import com.erudo.app.ui.theme.InkFaint
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SavedScreen(
    onDismiss: () -> Unit,
    viewModel: SavedViewModel = appViewModel { c -> SavedViewModel(c.cardRepository) },
) {
    val cards by viewModel.saved.collectAsStateWithLifecycle()
    var expanded by remember { mutableStateOf<CardEntity?>(null) }
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = Paper,
    ) {
        Box(modifier = Modifier.fillMaxSize().background(Paper)) {
            if (cards.isEmpty()) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    modifier = Modifier.align(Alignment.Center).padding(32.dp),
                ) {
                    Text(
                        text = "Nothing saved yet",
                        style = MaterialTheme.typography.titleLarge,
                        color = MaterialTheme.colorScheme.onBackground,
                    )
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = "Tap the bookmark on any card to keep it here.",
                        style = MaterialTheme.typography.bodyMedium,
                        color = InkMuted,
                    )
                }
            } else {
                LazyColumn(modifier = Modifier.fillMaxSize()) {
                    item {
                        Tag(
                            text = "SAVED",
                            modifier = Modifier
                                .padding(horizontal = 28.dp)
                                .padding(top = 16.dp, bottom = 18.dp),
                        )
                    }
                    items(cards, key = { it.id }) { card ->
                        SavedRow(card = card, onClick = { expanded = card })
                        HorizontalDivider(
                            color = InkFaint.copy(alpha = 0.4f),
                            thickness = 0.5.dp,
                            modifier = Modifier.padding(horizontal = 28.dp),
                        )
                    }
                }
            }
        }
    }

    expanded?.let { card ->
        DeepDiveSheet(card = card, onDismiss = { expanded = null })
    }
}

@Composable
private fun SavedRow(card: CardEntity, onClick: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(horizontal = 28.dp, vertical = 18.dp),
    ) {
        Tag(text = Archetype.fromRaw(card.archetypeRaw).label)
        Spacer(Modifier.height(8.dp))
        Text(
            text = card.headline,
            style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.onBackground,
        )
    }
}
