package pe.kawsayedge.app.ui.navigation

import androidx.compose.foundation.layout.Column
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Chat
import androidx.compose.material.icons.automirrored.outlined.Chat
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Map
import androidx.compose.material.icons.outlined.EmojiEvents
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.Map
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import pe.kawsayedge.app.ui.i18n.KawsayStrings
import pe.kawsayedge.app.ui.i18n.LocalStrings

/** Pestañas principales de la app, en el orden en que aparecen abajo. */
enum class KawsayTab(
    val route: Any,
    val label: (KawsayStrings) -> String,
    val selectedIcon: ImageVector,
    val icon: ImageVector
) {
    HOME(OnboardingRoute, { it.tabHome }, Icons.Filled.Home, Icons.Outlined.Home),
    ROUTE(RouteRoute, { it.tabRoute }, Icons.Filled.Map, Icons.Outlined.Map),
    TUTOR(TutorRoute, { it.tabTutor }, Icons.AutoMirrored.Filled.Chat, Icons.AutoMirrored.Outlined.Chat),
    CHALLENGES(ExercisesRoute, { it.tabChallenges }, Icons.Filled.EmojiEvents, Icons.Outlined.EmojiEvents)
}

@Composable
fun KawsayBottomBar(
    isSelected: (KawsayTab) -> Boolean,
    onSelect: (KawsayTab) -> Unit
) {
    val strings = LocalStrings.current
    Column {
        HorizontalDivider(color = MaterialTheme.colorScheme.outline)
        NavigationBar(
            containerColor = MaterialTheme.colorScheme.surface,
            tonalElevation = 0.dp
        ) {
            KawsayTab.entries.forEach { tab ->
                val selected = isSelected(tab)
                NavigationBarItem(
                    selected = selected,
                    onClick = { onSelect(tab) },
                    icon = {
                        Icon(
                            imageVector = if (selected) tab.selectedIcon else tab.icon,
                            contentDescription = tab.label(strings)
                        )
                    },
                    label = {
                        Text(
                            text = tab.label(strings),
                            style = MaterialTheme.typography.labelMedium,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    },
                    colors = NavigationBarItemDefaults.colors(
                        selectedIconColor = MaterialTheme.colorScheme.primary,
                        selectedTextColor = MaterialTheme.colorScheme.primary,
                        indicatorColor = MaterialTheme.colorScheme.primaryContainer,
                        unselectedIconColor = MaterialTheme.colorScheme.onSurfaceVariant,
                        unselectedTextColor = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                )
            }
        }
    }
}
