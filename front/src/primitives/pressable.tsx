import { type ComponentProps, useCallback } from "react";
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

type Props = {
	onPress: (e: GestureResponderEvent) => void;
	onLongPress?: (e: GestureResponderEvent) => void;
	children: React.ReactNode;
	disabled?: boolean;
	style?: ComponentProps<typeof View>["style"];
};

export const Pressable = ({
	onPress,
	children,
	style,
	disabled,
	onLongPress,
}: Props) => {
	const opacity = useSharedValue(1);
	const animatedStyle = useAnimatedStyle(() => ({ opacity: opacity.value }));
	const longPress = disabled ? undefined : onLongPress;
	const press = disabled ? undefined : onPress;
	return (
		<P
			disabled={disabled}
			android_disableSound={true}
			onPress={press}
			onLongPress={longPress}
		>
			<Animated.View style={[styles.root, animatedStyle, style]}>
				{children}
			</Animated.View>
		</P>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		borderRadius: theme.borderRadius.tile,
		paddingHorizontal: theme.gap(1),
		overflow: "hidden",
	},
}));
