import { t } from "i18next";
import type { ReactNode } from "react";
import {
	Text as RNText,
	type TextProps as RNTextProps,
	View,
} from "react-native";
import { StyleSheet, type UnistylesVariants } from "react-native-unistyles";
import type { RequireExactlyOne } from "type-fest";
import { TextVariants } from "@/theme";

type TextProps = UnistylesVariants<typeof styles> &
	RNTextProps &
	RequireExactlyOne<{
		content: string | undefined;
		children: ReactNode;
	}>;

export const Text = ({ content, children, ...props }: TextProps) => {
	styles.useVariants({
		variant: props.variant,
		color: props.color,
		loading: content === undefined && !children,
	});
	return (
		<RNText
			{...props}
			style={[styles.text, props.style]}
			android_hyphenationFrequency={"normal"}
		>
			{content ?? children ?? "LOADING"}
		</RNText>
	);
};

const styles = StyleSheet.create((theme) => ({
	text: {
		paddingRight: 0.001,
		fontSize: theme.fontSize.default, // to fix typing
		variants: {
			color: {
				primary: { color: theme.colors.text.primary },
				secondary: { color: theme.colors.text.secondary },
				default: { color: theme.colors.text.primary },
			},
			variant: TextVariants,
			loading: {
				true: {
					color: "transparent",
					userSelect: "none",
					backgroundColor: theme.colors.skeleton,
					borderRadius: theme.borderRadius.button,
				},
				false: {},
			},
		},
	},
	skeleton: {},
}));
