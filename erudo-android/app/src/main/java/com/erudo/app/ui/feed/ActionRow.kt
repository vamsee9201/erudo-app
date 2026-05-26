package com.erudo.app.ui.feed

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Bookmark
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.outlined.BookmarkBorder
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.KeyboardArrowDown
import androidx.compose.material.icons.automirrored.outlined.MenuBook
import androidx.compose.material.icons.outlined.Share
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.domain.Haptics
import com.erudo.app.ui.theme.BrandRed
import com.erudo.app.ui.theme.InkFaint
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper

@Composable
fun ActionRow(
    card: CardEntity,
    onSaveToggle: () -> Unit,
    onDeeper: () -> Unit,
    onSkip: () -> Unit,
    onLikeToggle: () -> Unit,
    onShare: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val view = LocalView.current

    Column(modifier = modifier) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(28.dp)
                .background(Brush.verticalGradient(listOf(Color.Transparent, Paper)))
        )
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .background(Paper)
                .padding(horizontal = 28.dp, vertical = 16.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween,
        ) {
            ActionButton(
                icon = if (card.isSaved) Icons.Filled.Bookmark else Icons.Outlined.BookmarkBorder,
                tint = if (card.isSaved) BrandRed else InkMuted,
                onClick = {
                    Haptics.soft(view)
                    onSaveToggle()
                },
            )
            ActionButton(
                icon = Icons.AutoMirrored.Outlined.MenuBook,
                tint = if (card.hasDeepDive) InkMuted else InkFaint,
                enabled = card.hasDeepDive,
                onClick = {
                    Haptics.soft(view)
                    onDeeper()
                },
            )
            ActionButton(
                icon = Icons.Outlined.KeyboardArrowDown,
                tint = InkMuted,
                onClick = {
                    Haptics.light(view)
                    onSkip()
                },
            )
            ActionButton(
                icon = if (card.isLiked) Icons.Filled.Favorite else Icons.Outlined.FavoriteBorder,
                tint = if (card.isLiked) BrandRed else InkMuted,
                countLabel = if (card.likeCount > 0) card.likeCount.toString() else null,
                onClick = {
                    Haptics.soft(view)
                    onLikeToggle()
                },
            )
            ActionButton(
                icon = Icons.Outlined.Share,
                tint = InkMuted,
                onClick = onShare,
            )
        }
    }
}

@Composable
private fun ActionButton(
    icon: ImageVector,
    tint: Color,
    onClick: () -> Unit,
    countLabel: String? = null,
    enabled: Boolean = true,
) {
    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        modifier = Modifier
            .size(width = 44.dp, height = 48.dp)
            .clickable(enabled = enabled, onClick = onClick),
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = tint,
            modifier = Modifier.size(22.dp),
        )
        Spacer(Modifier.height(3.dp))
        Text(
            text = countLabel ?: "0",
            color = InkMuted,
            fontSize = 11.sp,
            fontWeight = FontWeight.Medium,
            style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 0.sp),
            modifier = Modifier.alpha(if (countLabel == null) 0f else 1f),
        )
    }
}
