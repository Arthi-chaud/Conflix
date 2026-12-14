import { type ComponentProps, useCallback } from "react";
import {
	Pressable,
	type ButtonProps as RNButtonProps,
	Text,
	type TextStyle,
	type ViewStyle,
} from "react-native";
import Animated, {
	useAnimatedStyle,
	useSharedValue,
	withTiming,
} from "react-native-reanimated";
import { StyleSheet, type UnistylesVariants } from "react-native-unistyles";
import { Icon, type IconType } from "@/primitives/icons";
import { Animations } from "@/theme";

type ButtonProps = UnistylesVariants<typeof styles> & {
	labelStyle?: TextStyle;
	size?: "normal" | "small";
	containerStyle?: ViewStyle;
} & ComponentProps<typeof Pressable> &
	(
		| {
				icon?: IconType;
				iconPosition?: "left" | "right";
				title?: RNButtonProps["title"];
		  }
		| {
				icon?: never;
				iconPosition?: never;
				title: RNButtonProps["title"];
		  }
	);

export const Button = (props: ButtonProps) => {
	const scale = useSharedValue<number>(1);
	const handlePress = useCallback(() => {
		scale.value = Animations.pressable.scaleOnPress;
	}, []);
	const handleRelease = useCallback(() => {
		scale.value = 1;
	}, []);
	const animatedStyle = useAnimatedStyle(() => ({
		transform: [
			{
				scale: withTiming(scale.value, Animations.pressable.config),
			},
		],
	}));
	const variant = props.variant ?? "filled";
	const size = props.size ?? "normal";
	const iconColor =
		variant === "filled" ? ("inverse" as const) : ("primary" as const);
	const iconSize = size;
	styles.useVariants({
		variant,
		size,
		width: props.width ?? "fitContent",
		disabled: props.disabled ?? false,
	});
	const Container = Pressable;
	return (
		<Animated.View
			style={[styles.container, animatedStyle, props.containerStyle]}
		>
			<Container
				android_disableSound
				{...props}
				style={[styles.content]}
				onPress={!props.disabled ? props.onPress : undefined}
				onPressIn={!props.disabled ? handlePress : undefined}
				onPressOut={!props.disabled ? handleRelease : undefined}
			>
				{props.icon && props.iconPosition !== "right" ? (
					<Icon
						color={iconColor}
						size={iconSize}
						icon={props.icon}
						style={[styles.label as any, styles.icon]}
					/>
				) : undefined}
				{props.title && (
					<Text style={[styles.label, props.labelStyle]} selectable={false}>
						{props.title}
					</Text>
				)}
				{props.icon && props.iconPosition === "right" ? (
					<Icon
						icon={props.icon}
						color={iconColor}
						size="small"
						style={[styles.label as any, styles.icon]}
					/>
				) : undefined}
			</Container>
		</Animated.View>
	);
};

const styles = StyleSheet.create((theme, rt) => ({
	container: {
		elevation: 3,
		variants: {
			disabled: {
				true: {
					opacity: 0.5,
				},
				default: {},
			},
			variant: {
				text: { elevation: 0 },
				outlined: {
					borderWidth: theme.borderWidth,
					borderColor: theme.colors.text.primary,
				},
				filled: {
					backgroundColor: theme.colors.button,
				},
			},
			width: {
				fill: {
					width: "100%",
					display: "flex",
					justifyContent: "center",
				},
				fitContent: {
					display: "flex",
					flexDirection: "row",
				},
			},
		},
		borderRadius: theme.borderRadius.button,
	},
	content: {
		flexDirection: "row",
		display: "flex",
		alignItems: "center",
		justifyContent: "center",
		variants: {
			size: {
				small: {
					gap: theme.gap(0.75),
					paddingVertical: theme.gap(0.75),
					paddingHorizontal: theme.gap(1.25),
				},
				normal: {
					gap: theme.gap(1),
					paddingVertical: theme.gap(1),
					paddingHorizontal: theme.gap(1.5),
				},
			},
			width: {
				fill: { width: "100%" },
				fitContent: { width: "auto" },
			},
			disabled: { true: {}, default: {} },
			variant: {
				text: {},
				outlined: {},
				filled: {},
			},
		},
	},
	icon: {
		variants: {
			size: {
				small: { size: theme.fontSize.rem(rt, 1) } as unknown as {},
				normal: {},
			},
			width: {
				fill: {},
				fitContent: {},
			},
			disabled: { true: {}, default: {} },
			variant: {
				text: {},
				outlined: {},
				filled: {},
			},
		},
	},
	label: {
		...theme.fontStyles.medium,
		textAlign: "center",
		variants: {
			size: {
				small: {
					fontSize: theme.fontSize.rem(rt, 0.9),
				},
				normal: {
					fontSize: theme.fontSize.rem(rt, 1),
				},
			},
			width: {
				fill: {},
				fitContent: {},
			},
			disabled: { true: {}, default: {} },
			variant: {
				text: {
					color: theme.colors.text.primary,
				},
				outlined: {
					color: theme.colors.text.primary,
				},
				filled: {
					color: theme.colors.text.onAccentSurface,
				},
			},
		},
	},
}));
