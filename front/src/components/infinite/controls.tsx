import { useState } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Button } from "@/primitives/button";
import { Grid, type IconType, List } from "@/primitives/icons";

export type LayoutControl = { icon: IconType; onUpdate: () => void };

export const useLayoutControl = ({
	default: defaultLayout,
}: {
	default: "grid" | "list";
}) => {
	const [layout, setLayout] = useState(defaultLayout);

	return [
		layout,
		{
			icon: layout === "list" ? Grid : List,
			onUpdate: () => setLayout((l) => (l === "list" ? "grid" : "list")),
		},
	] as const;
};

export const ControlsComponent = ({ layout }: { layout?: LayoutControl }) => {
	return (
		<View style={styles.root}>
			<View style={{ flex: 1 }} />
			{layout && <Button icon={layout.icon} onPress={layout.onUpdate} />}
		</View>
	);
};

const styles = StyleSheet.create(() => ({
	root: {
		flexDirection: "row",
		justifyContent: "space-between",
		width: "100%",
	},
}));
