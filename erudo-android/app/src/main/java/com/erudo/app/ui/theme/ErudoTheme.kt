package com.erudo.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable

private val ErudoColorScheme = lightColorScheme(
    primary = BrandRed,
    onPrimary = Paper,
    secondary = Ink,
    onSecondary = Paper,
    background = Paper,
    onBackground = Ink,
    surface = Paper,
    onSurface = Ink,
    surfaceVariant = Paper,
    onSurfaceVariant = InkMuted,
    outline = InkFaint,
)

@Composable
fun ErudoTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = ErudoColorScheme,
        typography = ErudoTypography,
        content = content,
    )
}
