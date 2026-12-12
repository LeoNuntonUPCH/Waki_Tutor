package pe.kawsayedge.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val DaylightColorScheme = lightColorScheme(
    primary = ForestGreen,
    onPrimary = Color.White,
    primaryContainer = ForestGreenContainer,
    onPrimaryContainer = ForestGreen,
    secondary = IntiAmber,
    onSecondary = Color.White,
    secondaryContainer = AmberContainer,
    onSecondaryContainer = Color(0xFF78350F),
    background = AndeanCream,
    onBackground = SlateInk,
    surface = CardWhite,
    onSurface = SlateInk,
    surfaceVariant = Color(0xFFF1F5F9),
    onSurfaceVariant = MutedSlate,
    outline = BorderMist,
    outlineVariant = Color(0xFFEDEFF2),
    // Material 3 usa estos tonos en tarjetas, barra inferior y diálogos; sin ellos aparecen grises lilas.
    surfaceContainerLowest = Color.White,
    surfaceContainerLow = Color(0xFFFCFBF8),
    surfaceContainer = Color.White,
    surfaceContainerHigh = Color(0xFFF6F5F0),
    surfaceContainerHighest = Color(0xFFF1F0EA),
    surfaceTint = Color.Transparent,
    tertiary = Color(0xFF0E7490),
    onTertiary = Color.White,
    tertiaryContainer = Color(0xFFCFFAFE),
    onTertiaryContainer = Color(0xFF164E63),
    error = Color(0xFFDC2626),
    errorContainer = Color(0xFFFEE2E2),
    onErrorContainer = Color(0xFF7F1D1D)
)

private val OledPowerSaveColorScheme = darkColorScheme(
    primary = Color(0xFF52B788),
    onPrimary = Color(0xFF052E16),
    primaryContainer = ForestGreen,
    onPrimaryContainer = Color(0xFFD8F3DC),
    secondary = SunshineAmber,
    onSecondary = Color(0xFF451A03),
    secondaryContainer = Color(0xFF78350F),
    onSecondaryContainer = AmberContainer,
    background = OledBlack,
    onBackground = OledOnSurface,
    surface = OledSurface,
    onSurface = OledOnSurface,
    surfaceVariant = Color(0xFF162C22),
    onSurfaceVariant = Color(0xFFA7F3D0),
    outline = Color(0xFF2D6A4F),
    outlineVariant = Color(0xFF1F3A2E),
    surfaceContainerLowest = OledBlack,
    surfaceContainerLow = Color(0xFF0C1913),
    surfaceContainer = OledSurface,
    surfaceContainerHigh = Color(0xFF14281F),
    surfaceContainerHighest = Color(0xFF183026),
    surfaceTint = Color.Transparent,
    tertiary = Color(0xFF67E8F9),
    onTertiary = Color(0xFF083344),
    error = Color(0xFFF87171),
    errorContainer = Color(0xFF7F1D1D),
    onErrorContainer = Color(0xFFFEE2E2)
)

@Composable
fun KawsayTheme(
    useOledPowerSave: Boolean = false,
    content: @Composable () -> Unit
) {
    MaterialTheme(
        colorScheme = if (useOledPowerSave) OledPowerSaveColorScheme else DaylightColorScheme,
        typography = KawsayTypography,
        shapes = KawsayShapes,
        content = content
    )
}
