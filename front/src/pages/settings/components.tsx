import type { ReactNode } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { SectionHeader } from "@/components/section-header";
import { Text } from "@/primitives/text";

export const Section = ({
	title,
	children,
}: {
	title: string;
	children: ReactNode;
}) => {
	return (
		<>
			<SectionHeader title={title} variant="secondaryTitle" />
			<View style={styles.section}>{children}</View>
		</>
	);
};

export const Row = ({
	title,
	trailing,
}: {
	title: string;
	trailing: ReactNode;
}) => {
	return (
		<View style={styles.row}>
			<Text content={title} variant="itemLabel" />
			{trailing}
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	row: {
		flexDirection: "row",
		justifyContent: "space-between",
		alignItems: "center",
	},
	section: {
		gap: theme.gap(1.5),
		paddingHorizontal: theme.gap(2),
		paddingTop: theme.gap(1.5),
	},
}));
