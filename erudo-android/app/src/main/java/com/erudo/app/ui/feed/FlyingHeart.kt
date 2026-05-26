package com.erudo.app.ui.feed

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.LinearOutSlowInEasing
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.scale
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.unit.dp
import com.erudo.app.ui.theme.BrandRed
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import java.util.UUID

data class FlyingHeart(
    val id: String = UUID.randomUUID().toString(),
    val position: Offset,
)

@Composable
fun FlyingHeartView(
    heart: FlyingHeart,
    onComplete: (String) -> Unit,
) {
    val density = LocalDensity.current
    val scale = remember { Animatable(0.4f) }
    val alpha = remember { Animatable(1f) }
    val offsetY = remember { Animatable(0f) }

    LaunchedEffect(heart.id) {
        launch {
            scale.animateTo(
                targetValue = 1f,
                animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMedium),
            )
        }
        delay(300)
        launch { alpha.animateTo(0f, animationSpec = tween(600, easing = LinearOutSlowInEasing)) }
        launch { offsetY.animateTo(-60f, animationSpec = tween(600, easing = LinearOutSlowInEasing)) }
        delay(700)
        onComplete(heart.id)
    }

    val xDp = with(density) { heart.position.x.toDp() }
    val yDp = with(density) { heart.position.y.toDp() }
    val heartSize = 92.dp
    Box(
        modifier = Modifier
            .offset(x = xDp - heartSize / 2, y = yDp - heartSize / 2)
            .offset(y = offsetY.value.dp)
            .scale(scale.value)
            .alpha(alpha.value)
            .size(heartSize)
    ) {
        Icon(
            imageVector = Icons.Filled.Favorite,
            contentDescription = null,
            tint = BrandRed,
            modifier = Modifier.size(heartSize),
        )
    }
}
