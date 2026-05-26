package com.erudo.app.ui.feed

import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.ChatBubbleOutline
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.unit.dp
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.model.Archetype
import com.erudo.app.domain.Haptics
import com.erudo.app.ui.common.Tag
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper

@Composable
fun CardView(
    card: CardEntity,
    onFeedback: () -> Unit,
    onLike: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val view = LocalView.current
    val hearts = remember { mutableStateListOf<FlyingHeart>() }
    val latestOnLike by rememberUpdatedState(onLike)

    Box(
        modifier = modifier
            .fillMaxSize()
            .background(Paper)
            .pointerInput(card.id) {
                detectTapGestures(
                    onDoubleTap = { offset ->
                        if (!card.isLiked) {
                            latestOnLike()
                            Haptics.success(view)
                            hearts.add(FlyingHeart(position = offset))
                        }
                    }
                )
            }
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 28.dp)
                .padding(bottom = 80.dp),
        ) {
            Spacer(Modifier.height(56.dp))

            Row(verticalAlignment = Alignment.CenterVertically) {
                Tag(text = Archetype.fromRaw(card.archetypeRaw).label, modifier = Modifier.weight(1f))
                IconButton(
                    onClick = {
                        Haptics.soft(view)
                        onFeedback()
                    },
                    modifier = Modifier.size(34.dp).clip(CircleShape),
                ) {
                    Icon(
                        imageVector = Icons.Outlined.ChatBubbleOutline,
                        contentDescription = "Feedback",
                        tint = InkMuted,
                        modifier = Modifier.size(18.dp),
                    )
                }
            }
            Spacer(Modifier.height(14.dp))

            Text(
                text = card.headline,
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.onBackground,
            )

            Spacer(Modifier.height(18.dp))

            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                card.bodyParagraphs.forEach { paragraph ->
                    Text(
                        text = paragraph,
                        style = MaterialTheme.typography.bodyLarge,
                        color = MaterialTheme.colorScheme.onBackground,
                    )
                }
            }
        }

        hearts.forEach { heart ->
            FlyingHeartView(heart = heart, onComplete = { id -> hearts.removeAll { it.id == id } })
        }
    }
}
