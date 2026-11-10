import { Image as ExpoImage } from "expo-image";
import { View } from "react-native";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { ListItem } from "../list-item";
import { Tile } from "../tile";

export const PackageItem = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	const subtitle = p
		? p.releaseDate
			? `${p.artist.name} • ${p.releaseDate.getFullYear()}`
			: p.artist.name
		: undefined;
	return (
		<ListItem
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={subtitle}
			leadingRatio="poster"
			leading={
				<Image image={p?.poster} quality="original" containerRatio="poster" />
			}
		/>
	);
};

export const PackageTile = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	return (
		<Tile
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={p?.artist.name}
			imageRatio="poster"
		>
			<Image image={p?.poster} quality="original" containerRatio="poster" />
		</Tile>
	);
};

export const PackageLargeTile = ({
	package: p,
	backdropFallback,
}: {
	package:
		| PackageWithRelations<"banner" | "backdrop" | "poster" | "artist">
		| undefined;
	backdropFallback?: boolean;
}) => {
	const src = backdropFallback ? (p?.banner ?? p?.backdrop) : p?.banner;
	return (
		<Tile
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={p?.artist.name}
			imageRatio="thumbnail"
		>
			{src || src === undefined ? (
				<Image image={src} quality="original" containerRatio="thumbnail" />
			) : (
				<FallbackTileContent package={p} />
			)}
		</Tile>
	);
};

const Img = withUnistyles(ExpoImage);
const FallbackTileContent = ({
	package: p,
}: {
	package?: PackageWithRelations<"banner" | "backdrop" | "poster">;
}) => {
	return (
		<View style={styles.root}>
			<Img
				style={styles.background}
				placeholder={
					p?.poster ? { blurhash: p?.poster?.blurhash ?? undefined } : undefined
				}
				placeholderContentFit="cover"
			/>
			{p?.poster && (
				<View style={styles.posterContainer}>
					<Image image={p?.poster} quality="original" containerRatio="poster" />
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
