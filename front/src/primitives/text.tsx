import type { ReactNode } from "react";
import { Text as RNText, type TextProps as RNTextProps } from "react-native";
import { StyleSheet, type UnistylesVariants } from "react-native-unistyles";
import type { RequireExactlyOne } from "type-fest";
import { BaseTheme, fontSizeAndLineHeight } from "@/theme";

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

const styles = StyleSheet.create((theme, rt) => ({
	text: {
		paddingRight: 0.001,
		fontSize: rt.fontScale, // to fix typing
		variants: {
			color: {
				primary: { color: theme.colors.text.primary },
				secondary: { color: theme.colors.text.secondary },
				default: { color: theme.colors.text.primary },
			},
			variant: {
				title: {
					overflow: "visible" as const,
					...fontSizeAndLineHeight(rt, 2, 1.2),
					...BaseTheme.fontStyles.semiBold,
				},
				secondaryTitle: {
					...fontSizeAndLineHeight(rt, 1.5, 1.2),
					...BaseTheme.fontStyles.regular,
				},
				thirdTitle: {
					...fontSizeAndLineHeight(rt, 1.25),
					...BaseTheme.fontStyles.regular,
				},
				itemLabel: {
					...fontSizeAndLineHeight(rt, 1.125),
					...BaseTheme.fontStyles.medium,
				},
				itemText: {
					...fontSizeAndLineHeight(rt, 1),
					...BaseTheme.fontStyles.regular,
				},
				buttonLabel: {
					...fontSizeAndLineHeight(rt, 1),
					...BaseTheme.fontStyles.medium,
				},
			},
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
