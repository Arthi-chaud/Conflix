import { useEffect, useMemo, useState } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import type { BackgroundGradientProps } from "./props";

const DefaultColors: [string, string, string, string, string] = [
	"transparent",
	"transparent",
	"transparent",
	"transparent",
	"transparent",
];

export const BackgroundGradient = ({ image }: BackgroundGradientProps) => {
	const [colors, setColors] =
		useState<[string, string, string, string, string]>(DefaultColors);
	const gradient = useMemo(() => {
		const [color1, color2, color3, color4, color5] = colors;
		return `
		radial-gradient(ellipse at 10% 90%, ${color1} 0%, transparent 55%),
		radial-gradient(ellipse at 90% 90%, ${color2} 0%, transparent 55%),
		radial-gradient(ellipse at 90% 10%, ${color3} 0%, transparent 55%),
		radial-gradient(ellipse at 10% 10%, ${color4} 0%, transparent 55%),
		radial-gradient(ellipse at 0% 100%, ${color5} 0%, transparent 55%)`;
	}, [colors]);

	useEffect(() => {
		if (image?.colors?.length === 5) {
			setColors(image.colors as any);
		} else {
			setColors(DefaultColors);
		}
	}, [image]);

	return (
		<View style={[styles.gradient, { background: gradient } as any]}></View>
	);
};

const styles = StyleSheet.create((theme) => ({
	gradient: {
		width: "100dvw" as any,
		height: "100dvh" as any,
		position: "fixed" as "absolute",
		top: 0,
		left: 0,
		zIndex: -1,
		opacity: theme.name === "light" ? 0.5 : 0.4,
	},
}));
