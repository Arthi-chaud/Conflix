import { Image as ExpoImage } from "expo-image";
import type { ComponentProps } from "react";
import { View } from "react-native";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { Image as ImageComponent } from "@/components/image";
import type { Image } from "@/models/image";
import { Tile } from "./tile";

export const LargeTile = ({
	thumbnail,
	fallbackPoster,
	...tileProps
}: Omit<ComponentProps<typeof Tile>, "imageRatio" | "children"> & {
	thumbnail: Image | undefined | null; // A thumbnail
	fallbackPoster: Image | undefined | null; // A poster
}) => {
	return (
		<Tile {...tileProps} imageRatio="thumbnail">
			{thumbnail || thumbnail === undefined ? (
				<ImageComponent
					image={thumbnail}
					quality="original"
					containerRatio="thumbnail"
				/>
			) : (
				<FallbackTileContent poster={fallbackPoster} />
			)}
		</Tile>
	);
};

const Img = withUnistyles(ExpoImage);
const FallbackTileContent = ({
	poster,
}: {
	poster: Image | null | undefined;
}) => {
	return (
		<View style={styles.root}>
			<Img
				style={styles.background}
				placeholder={
					poster ? { blurhash: poster.blurhash ?? undefined } : undefined
				}
				placeholderContentFit="cover"
			/>
			{poster && (
				<View style={styles.posterContainer}>
					<ImageComponent
						image={poster}
						quality="original"
						containerRatio="poster"
					/>
				</View>
			)}
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		borderRadius: theme.borderRadius.tile,
		position: "relative",
		overflow: "hidden",
	},
	posterContainer: {
		flex: 1,
		padding: theme.gap(1),
		justifyContent: "center",
	},
	background: {
		width: "100%",
		height: "100%",
		position: "absolute",
		backgroundColor: theme.colors.skeleton,
	},
}));
