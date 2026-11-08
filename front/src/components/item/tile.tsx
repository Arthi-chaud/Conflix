import type { Href } from "expo-router";
import type { ComponentProps } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Image as ImageComponent } from "@/components/image";
import type { Image } from "@/models/image";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";

export const Tile = ({
	title,
	subtitle,
	image,
	href,
	onPress,
	imageRatio,
}: {
	title?: string;
	subtitle?: string | null;
	image?: Image | null;
	imageRatio?: ComponentProps<typeof ImageComponent>["containerRatio"];
	href?: Href;
	onPress?: () => void;
}) => {
	styles.useVariants({
		image: imageRatio ?? "avatar",
		hasSubtitle: subtitle !== null,
	});
	return (
		<Pressable
			disabled={title === undefined}
			style={styles.root}
			href={href}
			onPress={onPress ?? (() => {})}
		>
			<View style={styles.image}>
				<ImageComponent
					image={image}
					quality="original"
					containerRatio={imageRatio ?? "avatar"}
				/>
			</View>
			<View style={styles.labels}>
				{/*TODO: Skeleton*/}
				<Text content={title ?? ""} variant="itemLabel" numberOfLines={1} />
				{/*TODO: Skeleton*/}
				{subtitle !== null && (
					<Text content={subtitle ?? ""} variant="itemText" numberOfLines={1} />
				)}
			</View>
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		padding: theme.gap(1),
		gap: theme.gap(1),
	},
	image: {
		variants: {
			image: {
				poster: { aspectRatio: 2 / 3 },
				thumbnail: { aspectRatio: 16 / 9 },
				avatar: { aspectRatio: 1 },
			},
		},
	},
	labels: {
		variants: {
			hasSubtitle: {
				true: {},
				false: { alignItems: "center", paddingBottom: theme.gap(0.5) },
			},
		},
	},
}));
