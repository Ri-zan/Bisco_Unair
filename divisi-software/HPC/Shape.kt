package com.bisco.hpc.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.dp

/**
 * Factory for Android — Shapes (DesignApp.md)
 * Strict rules:
 * - Buttons / TextFields: 3.dp
 * - Cards / Modals: 10.dp
 * - Large Bottom Sheets: 20.dp top corners
 * - Strictly NO CircleShape for buttons unless it is a floating action button or connection pulse dot.
 */
val Shapes = Shapes(
    extraSmall = RoundedCornerShape(3.dp),
    small = RoundedCornerShape(3.dp),                                  // Buttons, TextFields
    medium = RoundedCornerShape(10.dp),                                // Cards, Modals
    large = RoundedCornerShape(10.dp),                                 // Dialogs
    extraLarge = RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp)  // Large Bottom Sheets
)

val ButtonShape = RoundedCornerShape(3.dp)
val TextFieldShape = RoundedCornerShape(3.dp)
val CardShape = RoundedCornerShape(10.dp)
val ModalShape = RoundedCornerShape(10.dp)
val BottomSheetShape = RoundedCornerShape(topStart = 20.dp, topEnd = 20.dp)
