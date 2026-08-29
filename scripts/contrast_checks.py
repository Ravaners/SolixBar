#!/usr/bin/env python3
"""Fail when SolixBar's semantic palette loses readable light/dark contrast."""

from __future__ import annotations


def channel(value: float) -> float:
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def luminance(color: tuple[float, float, float]) -> float:
    red, green, blue = (channel(value) for value in color)
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue


def contrast(foreground: tuple[float, float, float], background: tuple[float, float, float]) -> float:
    lighter, darker = sorted((luminance(foreground), luminance(background)), reverse=True)
    return (lighter + 0.05) / (darker + 0.05)


LIGHT_BACKGROUND = (0.97, 0.985, 0.98)
DARK_BACKGROUNDS = ((0.08, 0.10, 0.11), (0.07, 0.08, 0.09))

LIGHT_COLORS = {
    "primary": (0.08, 0.08, 0.08),
    "secondary": (0.34, 0.34, 0.34),
    "batteryHigh": (0.00, 0.36, 0.12),
    "batteryMedium": (0.54, 0.35, 0.00),
    "batteryLow": (0.69, 0.00, 0.13),
    "solar": (0.68, 0.34, 0.00),
    "home": (0.00, 0.20, 0.80),
    "gridExport": (0.34, 0.10, 0.58),
    "discharging": (0.55, 0.12, 0.00),
    "yield": (0.42, 0.16, 0.70),
}

DARK_COLORS = {
    "primary": (0.98, 0.98, 0.98),
    "secondary": (0.86, 0.86, 0.86),
    "batteryHigh": (0.42, 1.00, 0.58),
    "batteryMedium": (1.00, 0.85, 0.30),
    "batteryLow": (1.00, 0.42, 0.46),
    "solar": (1.00, 0.82, 0.30),
    "home": (0.40, 0.88, 1.00),
    "gridExport": (0.82, 0.65, 1.00),
    "discharging": (1.00, 0.55, 0.32),
    "yield": (0.84, 0.69, 1.00),
}


def verify(colors: dict[str, tuple[float, float, float]], backgrounds, mode: str) -> None:
    for background in backgrounds:
        for name, color in colors.items():
            ratio = contrast(color, background)
            if ratio < 4.5:
                raise SystemExit(f"{mode} contrast too low for {name}: {ratio:.2f}:1")


verify(LIGHT_COLORS, (LIGHT_BACKGROUND,), "light")
verify(DARK_COLORS, DARK_BACKGROUNDS, "dark")
print("Contrast palette verified: every tested text color is at least 4.5:1.")
