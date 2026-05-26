package com.erudo.app.ui.root

import androidx.compose.animation.animateColorAsState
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
import androidx.compose.foundation.layout.width
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.erudo.app.ui.theme.BrandRed
import com.erudo.app.ui.theme.Ink
import com.erudo.app.ui.theme.InkMuted
import com.erudo.app.ui.theme.Paper

@Composable
fun TopIndicator(
    sections: List<String>,
    selectedIndex: Int,
    onSelect: (Int) -> Unit,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .background(Paper)
            .padding(vertical = 6.dp),
        horizontalArrangement = Arrangement.Center,
    ) {
        sections.forEachIndexed { idx, label ->
            if (idx > 0) Spacer(Modifier.width(28.dp))
            TabItem(label = label, isSelected = idx == selectedIndex, onClick = { onSelect(idx) })
        }
    }
}

@Composable
private fun TabItem(label: String, isSelected: Boolean, onClick: () -> Unit) {
    val labelColor by animateColorAsState(
        targetValue = if (isSelected) Ink else InkMuted,
        label = "tabLabel",
    )
    val underline by animateColorAsState(
        targetValue = if (isSelected) BrandRed else Color.Transparent,
        label = "tabUnderline",
    )
    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        modifier = Modifier.clickable(onClick = onClick).padding(horizontal = 4.dp),
    ) {
        Text(
            text = label.uppercase(),
            style = MaterialTheme.typography.labelSmall,
            color = labelColor,
        )
        Spacer(Modifier.height(5.dp))
        Box(
            modifier = Modifier
                .size(width = 22.dp, height = 1.5.dp)
                .background(underline)
        )
    }
}
