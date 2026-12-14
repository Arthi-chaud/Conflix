import { type Href, Link } from "expo-router";
import { type ComponentProps, Fragment } from "react";
import {
	type GestureResponderEvent,
	Pressable as P,
	type View,
} from "react-native";
import Animated, {
	useAnimatedStyle,
	useSharedValue,
} from "react-native-reanimated";
import { StyleSheet } from "react-native-unistyles";
import type { RequireAtLeastOne } from "type-fest";

type Props = {
	onLongPress?: (e: GestureResponderEvent) => void;
	children: React.ReactNode;
	disabled?: boolean;
	style?: ComponentProps<typeof View>["style"];
} & RequireAtLeastOne<{
	href: Href;
	onPress: (e: GestureResponderEvent) => void;
}>;

export const Pressable = ({
	onPress,
	children,
	style,
	disabled,
	onLongPress,
	href,
}: Props) => {
	styles.useVariants({ disabled: disabled === true });
	const opacity = useSharedValue(1);
	const animatedStyle = useAnimatedStyle(() => ({ opacity: opacity.value }));
	const longPress = disabled ? undefined : onLongPress;
	const press = disabled ? undefined : onPress;
	const Container = href
		? (props: any) => (
				<Link
					href={href}
					asChild
					{...props}
					style={{
						// NOTE: For web
						justifyContent: "center",
						alignItems: "center",
						display: "flex",
					}}
				/>
			)
		: Fragment;
	return (
		<Container>
			<P
				disabled={disabled}
				android_disableSound={true}
				onPress={press}
				onLongPress={longPress}
				style={href ? { flex: 1 } : undefined}
			>
				<Animated.View
					style={[styles.root, animatedStyle, styles.disabledState, style]}
				>
					{children}
				</Animated.View>
			</P>
		</Container>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		borderRadius: theme.borderRadius.tile,
		padding: theme.gap(1),
		overflow: "hidden",
		userSelect: "all",
		backgroundColor: "transparent",
		transitionTimingFunction: "quad",
		transitionProperty: "background-color",
		transitionDuration: `.${theme.animations.fades.duration}s`,
		_hover: { backgroundColor: theme.colors.ripple },
	},
	disabledState: {
		variants: { disabled: { true: { opacity: 0.5 }, false: {} } },
	},
}));
