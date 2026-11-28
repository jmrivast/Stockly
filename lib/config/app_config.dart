import 'package:flutter/material.dart';

const primary = Color(0xFF0F766E),
    dark = Color(0xFF123C36),
    background = Color(0xFFFAFCFB),
    soft = Color(0xFFE9F4EF),
    muted = Color(0xFF60746D),
    warning = Color(0xFF986415);

Color appMuted(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

Color appWarning(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFFFD18A)
    : warning;

Color appWarningSurface(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF40301D)
    : const Color(0xFFFFF3DE);
