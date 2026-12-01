import { DeviceType, deviceType } from "expo-device";
import { Pressable } from "react-native";
import Toast, { type ToastConfig } from "react-native-toast-message";
import { StyleSheet } from "react-native-unistyles";
import { Check, Err, Icon } from "@/primitives/icons";
import { Text } from "@/primitives/text";

type ToastProps = { text: string };

export const showSuccessToast = (t: ToastProps) => {
	Toast.hide();
	Toast.show({ type: "success", text1: t.text });
};
export const showErrorToast = (t: ToastProps) => {
	Toast.hide();
	Toast.show({ type: "error", text1: t.text });
};

type ToastComponentProps = { text: string; variant: "success" | "error" };

export const ToastComponent = ({ text, variant }: ToastComponentProps) => {
	styles.useVariants({ variant, isPhone: deviceType === DeviceType.PHONE });
	return (
		<Pressable style={styles.root} onPress={() => Toast.hide()}>
			<Icon
				icon={variant === "success" ? Check : Err}
				variant="Bold"
				style={styles.icon}
			/>
			<Text variant="thirdTitle" style={styles.text}>
				{text}
			</Text>
		</Pressable>
	);
};

const toastConfig: ToastConfig = {
	success: ({ text1 }) => (
		<ToastComponent text={text1 ?? ""} variant="success" />
	),
	error: ({ text1 }) => <ToastComponent text={text1 ?? ""} variant="error" />,
};

export const ToastManager = () => {
	return <Toast config={toastConfig} />;
};

const styles = StyleSheet.create((theme, rt) => ({
	root: {
		variants: {
			isPhone: {
				false: {
					alignSelf: "flex-end",
					marginRight: theme.gap(2),
				},
				true: {},
			},
		},
		maxWidth: rt.screen.width * 0.9,
		backgroundColor: theme.colors.background,
		borderWidth: theme.borderWidth,
		borderColor: theme.colors.divider,
		borderRadius: theme.borderRadius.tile * 1.5,
		padding: theme.gap(2),
		flexDirection: "row",
		justifyContent: "center",
		alignItems: "center",
		gap: theme.gap(1.5),
		elevation: 10,
	},
	icon: {
		variants: {
			variant: {
				success: { color: theme.colors.success },
				error: { color: theme.colors.error },
			},
		},
	},
	text: {
		flex: deviceType === DeviceType.PHONE ? 1 : undefined,
	},
}));
