import { type ComponentProps, ComponentType } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Text } from "@/primitives/text";

export const SectionHeader = ({
	title,
	variant,
}: {
	title: string | undefined;
	variant?: ComponentProps<typeof Text>["variant"];
}) => {
	return (
		<View style={styles.root}>
			<Text content={title} variant={variant ?? "thirdTitle"} />
		</View>
	);
};
const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		flexDirection: "row",
		paddingHorizontal: theme.gap(1.5),
		paddingBottom: theme.gap(0.5),
		paddingTop: theme.gap(2),
		width: "100%",
	},
}));
