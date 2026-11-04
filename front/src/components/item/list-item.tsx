import type { Href } from "expo-router";
import type { ComponentProps, ReactNode } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import type { Image } from "@/components/image";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";

export const ListItem = ({
	title,
	subtitle,
	leading,
	href,
	onPress,
	leadingRatio,
}: {
	title?: string;
	subtitle?: string | null;
	leading?: ReactNode;
	leadingRatio?: ComponentProps<typeof Image>["containerRatio"];
	href?: Href;
	onPress?: () => void;
}) => {
	styles.useVariants({ leading: leadingRatio ?? "avatar" });
	return (
		<Pressable
			disabled={title === undefined}
			style={styles.root}
			href={href}
			onPress={onPress ?? (() => {})}
		>
			{leading && <View style={styles.leading}>{leading}</View>}
			<View style={styles.label}>
				{/*TODO: skeleton for text*/}
				<Text content={title ?? ""} variant="itemLabel" selectable={false} />
				{/*TODO: skeleton for text*/}
				{subtitle !== null && (
					<Text
						content={subtitle ?? ""}
						variant="itemText"
						selectable={false}
					/>
				)}
			</View>
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		flexDirection: "row",
		alignItems: "center",
		paddingHorizontal: theme.gap(1),
		paddingVertical: theme.gap(1),
		gap: theme.gap(2),
	},
	leading: {
		aspectRatio: 1,
		width: 56,
		variants: {
			leading: {
				poster: { aspectRatio: 2 / 3 },
				thumbnail: { aspectRatio: 16 / 9 },
				avatar: { aspectRatio: 1 },
			},
		},
	},
	label: { flex: 1, justifyContent: "space-evenly" },
}));
