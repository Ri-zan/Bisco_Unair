package com.bisco.hpc.ui.theme

import android.app.Activity
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.unit.dp
import androidx.core.view.WindowCompat

// Flat industrial design: Zero elevation dependency across all components
val ZeroElevation = 0.dp

/**
 * Strict Dark Color Scheme for HPC based on DesignApp.md.
 * Canvas is ObsidianCanvas (#101010).
 * Action surfaces use CarbonLift (#1D1A18).
 * Figures/text use Bone (#EEEEEE).
 */
private val DarkColorScheme = darkColorScheme(
    primary = CarbonLift,
    onPrimary = Bone,
    primaryContainer = GraphiteMid,
    onPrimaryContainer = Bone,
    inversePrimary = Chalk,

    secondary = CarbonLift,
    onSecondary = Bone,
    secondaryContainer = GraphiteMid,
    onSecondaryContainer = Bone,

    tertiary = PaleStone,
    onTertiary = ObsidianCanvas,

    background = ObsidianCanvas,
    onBackground = Bone,

    surface = ObsidianCanvas,
    onSurface = Bone,
    surfaceVariant = CarbonLift,
    onSurfaceVariant = WarmGranite,
    inverseSurface = Bone,
    inverseOnSurface = ObsidianCanvas,

    // Completely disable surface tint overlay to prevent Material 3 elevation tinting
    surfaceTint = Color.Transparent,

    outline = AshStroke,
    outlineVariant = AshStroke,

    error = SignalOrange,
    onError = Bone
)

/**
 * HPCTheme:
 * - STRICTLY DARK MODE: Forces DarkColorScheme regardless of system settings.
 * - Dynamic color is explicitly disabled.
 * - Enforces flat terminal war room aesthetic with 0dp elevation/shadow dependency.
 */
@Composable
fun HPCTheme(
    content: @Composable () -> Unit
) {
    // Strictly force dark color scheme regardless of system light/dark theme settings
    val colorScheme = DarkColorScheme
    val view = LocalView.current

    if (!view.isInEditMode) {
        SideEffect {
            val window = (view.context as? Activity)?.window
            if (window != null) {
                // Set system status bar and navigation bar to ObsidianCanvas
                window.statusBarColor = ObsidianCanvas.toArgb()
                window.navigationBarColor = ObsidianCanvas.toArgb()
                val insetsController = WindowCompat.getInsetsController(window, view)
                insetsController.isAppearanceLightStatusBars = false
                insetsController.isAppearanceLightNavigationBars = false
            }
        }
    }

    MaterialTheme(
        colorScheme = colorScheme,
        typography = Typography,
        shapes = Shapes,
        content = content
    )
}
