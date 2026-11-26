import { useAtomValue } from "jotai";
import { useEffect, useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { backgroundGradientColors } from "@/state/background-gradient";

const colorVars = [0, 1, 2, 3, 4].map((i) => `--gradient-color-${i}`);
const BackgroundViewId = "gradient-background" as const;

export const BackgroundGradient = () => {
	const colorValues = useAtomValue(backgroundGradientColors);
	const gradient = useMemo(() => {
		const [color1, color2, color3, color4, color5] = colorVars;
		return `
		radial-gradient(ellipse at 10% 90%, var(${color1}) 0%, transparent 55%),
		radial-gradient(ellipse at 90% 90%, var(${color2}) 0%, transparent 55%),
		radial-gradient(ellipse at 90% 10%, var(${color3}) 0%, transparent 55%),
		radial-gradient(ellipse at 10% 10%, var(${color4}) 0%, transparent 55%),
		radial-gradient(ellipse at 0% 100%, var(${color5}) 0%, transparent 55%)`;
	}, []);

	useEffect(() => {
		const view = document.getElementById(BackgroundViewId)!;
		colorVars.forEach((colorVar, idx) => {
			const colorValue = colorValues[idx];
			view.style.setProperty(colorVar, colorValue);
		});
	}, [colorValues]);

	return (
		<View style={styles.root}>
			<View
				id={BackgroundViewId}
				style={[styles.gradient, { background: gradient } as any]}
			/>
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		width: "100dvw" as any,
		height: "100dvh" as any,
		position: "absolute",
		top: 0,
		left: 0,
		zIndex: -1,
		backgroundColor: theme.colors.background,
	},
	gradient: {
		flex: 1,
		transition: colorVars.map((colorVar) => `${colorVar} .3s`).join(", "),
		opacity: theme.name === "light" ? 0.5 : 0.4,
	},
}));
