import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";

export const PackageItem = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	return (
		<Pressable style={styles.root} href={p ? `/packages/${p.id}` : undefined}>
			<View style={styles.leading}>
				<Image image={p?.poster} quality="original" containerRatio="poster" />
			</View>
			<View style={styles.label}>
				<Text content={p?.name ?? ""} variant="itemLabel" selectable={false} />
				<Text
					content={p?.artist.name ?? ""}
					variant="itemText"
					selectable={false}
				/>
			</View>
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		flexDirection: "row",
		paddingHorizontal: theme.gap(1),
		paddingVertical: theme.gap(1),
		gap: theme.gap(2),
	},
	leading: { aspectRatio: 2 / 3, width: 56 },
	label: { flex: 1, justifyContent: "space-evenly" },
}));
