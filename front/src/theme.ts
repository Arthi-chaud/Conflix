import { StyleSheet } from "react-native-unistyles";

export const LightTheme = {};
export const DarkTheme = {};
export const Breakpoints = {};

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
	// breakpoints: Breakpoints, //TODO: uncomment when breakpoints will be set
	settings: {}, // TODO: Initial color scheme
});
