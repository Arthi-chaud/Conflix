import { Appearance } from "react-native";
import { Easing } from "react-native-reanimated";
import { StyleSheet, type UnistylesBreakpoints } from "react-native-unistyles";
import { colorSchemePreference } from "@/state/color-scheme";
import { store } from "@/state/store";

export const Animations = {
	fades: {
		easing: Easing.quad,
		duration: 200,
	},
	progress: {
		easing: Easing.linear,
		duration: 500,
	},
	pressable: {
		scaleOnPress: 0.98,
		opacityOnPress: 0.6,
		config: { duration: 200 },
	},
};

const FontFamily = "Manrope";

export const BaseTheme = {
	gap: (n: number) => n * 8,
	// TODO Use font size from device
	fontSize: {
		default: 14,
		rem: (ratio: number) => 14 * ratio,
	},
	layout: {
		grid: {
			columnCount: {
				xs: 3,
				sm: 4,
				md: 5,
				lg: 6,
				xl: 7,
			} satisfies Record<keyof typeof Breakpoints, number>,
		},

		largeGrid: {
			columnCount: {
				xs: 1,
				sm: 2,
				md: 2,
				lg: 3,
				xl: 4,
			} satisfies Record<keyof typeof Breakpoints, number>,
		},
	},

	animations: Animations,
	borderRadius: { tile: 8, button: 32 }, // TODO Normalise?
	borderWidth: 2,
	fontStyles: {
		light: {
			fontFamily: FontFamily,
			fontWeight: 300,
		},
		regular: {
			fontFamily: FontFamily,
			fontWeight: 400,
		},
		medium: {
			fontFamily: FontFamily,
			fontWeight: 500,
		},
		semiBold: {
			fontFamily: FontFamily,
			fontWeight: 600,
		},
		bold: {
			fontFamily: FontFamily,
			fontWeight: 700,
		},
	} as const,
};

export const fontSizeAndLineHeight = (rem: number, lineHeightRatio = 1.5) => ({
	fontSize: BaseTheme.fontSize.rem(rem),
	lineHeight: BaseTheme.fontSize.rem(lineHeightRatio * rem),
});

export const TextVariants = {
	title: {
		overflow: "visible" as const,
		...fontSizeAndLineHeight(2, 1.2),
		...BaseTheme.fontStyles.semiBold,
	},
	secondaryTitle: {
		...fontSizeAndLineHeight(1.5, 1.2),
		...BaseTheme.fontStyles.regular,
	},
	thirdTitle: {
		...fontSizeAndLineHeight(1.25),
		...BaseTheme.fontStyles.regular,
	},
	itemLabel: {
		...fontSizeAndLineHeight(1.125),
		...BaseTheme.fontStyles.medium,
	},
	itemText: {
		...fontSizeAndLineHeight(1),
		...BaseTheme.fontStyles.regular,
	},
	buttonLabel: {
		...fontSizeAndLineHeight(1),
		...BaseTheme.fontStyles.medium,
	},
} as const;

export const LightTheme = {
	...BaseTheme,
	name: "light" as const,
	colors: {
		text: {
			primary: "#242120",
			secondary: "rgba(0, 0, 0, 0.38)",
			onAccentSurface: "#ffffff",
			error: "#ff2c2c",
		},
		skeleton: "rgba(0, 0, 0, 0.18)",
		ripple: "rgba(0, 0, 0, 0.08)",
		error: "#ff2c2c",
		success: "green",
		divider: "rgba(0, 0, 0, 0.18)",
		button: "#242120",
		background: "#efefef",
	},
};
export const DarkTheme = {
	...BaseTheme,
	name: "dark" as const,
	colors: {
		text: {
			primary: "#ffffff",
			secondary: "rgba(255, 255, 255, 0.58)",
			onAccentSurface: "#000000",
		},
		skeleton: "rgba(255, 255, 255, 0.13)",
		ripple: "rgba(255, 255, 255, 0.08)",
		error: "#ff2c2c",
		success: "green",
		divider: "rgba(255, 255, 255, 0.13)",
		button: "#efefef",
		background: "#242120",
	},
};

// Note: Values are taken from the Unistyles doc
export const Breakpoints = {
	xs: 0,
	sm: 576,
	md: 768,
	lg: 992,
	xl: 1200,
} as const;

export const resolveBreakpoint = (
	breakpoint: keyof UnistylesBreakpoints | undefined,
) => {
	return breakpoint === "portrait"
		? "sm"
		: breakpoint === "landscape"
			? "md"
			: (breakpoint ?? "sm");
};

export const getBreakpoint = (width: number) => {
	const entries = Object.entries(Breakpoints);
	const res = entries.findLastIndex(([_, bp]) => bp < width);
	if (res === -1) return "xs";
	return entries[res][0] as keyof typeof Breakpoints;
};

export const AppThemes = {
	light: { ...LightTheme, op: DarkTheme },
	dark: { ...DarkTheme, op: LightTheme },
};

type AppThemes = typeof AppThemes;
type AppBreakpoints = typeof Breakpoints;

declare module "react-native-unistyles" {
	export interface UnistylesThemes extends AppThemes {}
	export interface UnistylesBreakpoints extends AppBreakpoints {}
}

StyleSheet.configure({
	themes: AppThemes,
	breakpoints: Breakpoints, //TODO: uncomment when breakpoints will be set
	settings: {
		initialTheme: () => {
			const pref = store.get(colorSchemePreference);
			if (pref === "system") {
				const appearance = Appearance.getColorScheme();
				if (appearance === null) return "light";
				return appearance ?? "light";
			}
			return pref;
		},
	},
});
