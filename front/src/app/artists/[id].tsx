import { useLocalSearchParams } from "expo-router";
import { useTranslation } from "react-i18next";
import { ScrollView, View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getArtist, getExtras, getMovies, getPackages } from "@/api/queries";
import { useQuery } from "@/api/query";
import { Image } from "@/components/image";
import { InfiniteRow } from "@/components/infinite/row";
import { ExtraTile } from "@/components/item/resource/extra";
import { MovieLargeTile } from "@/components/item/resource/movie";
import { PackageTile } from "@/components/item/resource/package";
import { SectionHeader } from "@/components/section-header";
import { ExtraSortingKey } from "@/models/extra";
import { MovieSortingKey } from "@/models/movie";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";
import { Artist } from "@/primitives/icons";
import { Text } from "@/primitives/text";
import { useImageColorGradient } from "@/state/background-gradient";
import { Breakpoints } from "@/theme";

export default function ArtistPage() {
	const { id: artistId } = useLocalSearchParams<{ id: string }>();
	const { data: artist } = useQuery(getArtist(artistId, ["image", "metadata"]));
	const { t } = useTranslation();
	useImageColorGradient(artist?.image);
	return (
		<ScrollView style={styles.root} contentContainerStyle={styles.content}>
			<View style={styles.header}>
				<View style={styles.avatarContainer}>
					<Image
						image={artist?.image}
						fallbackIcon={Artist}
						style={styles.avatar}
						containerRatio="avatar"
						quality="original"
					/>
				</View>
				<View style={styles.artistName}>
					<Text content={artist?.name} variant="title" />
				</View>
			</View>
			<InfiniteRow
				header={<SectionHeader title={t("models.packages_plural")} />}
				query={getPackages({
					filters: { artist: artistId },
					sort: PackageSortingKey.ReleaseDate,
					order: SortOrder.Desc,
					include: ["artist", "poster"],
				})}
				render={(p) => <PackageTile package={p} />}
			/>
			<InfiniteRow
				header={<SectionHeader title={t("models.movie_plural")} />}
				query={getMovies({
					filters: { artist: artistId },
					sort: MovieSortingKey.Name,
					order: SortOrder.Asc,
					include: ["thumbnail", "file"],
				})}
				render={(m) => (
					<MovieLargeTile
						movie={m}
						secondTitle="duration"
						//TODO:
						onPress={() => {}}
					/>
				)}
			/>
			<InfiniteRow
				header={<SectionHeader title={t("models.extra_plural")} />}
				query={getExtras({
					filters: { artist: artistId },
					sort: ExtraSortingKey.Name,
					order: SortOrder.Desc,
					include: ["artist", "thumbnail", "file"],
				})}
				render={(e) => <ExtraTile extra={e} secondTitle="duration" />}
			/>
			{artist?.metadata.description !== null && (
				<>
					<SectionHeader title={t("sections.description")} />
					<View style={styles.description}>
						<Text content={artist?.metadata.description} variant="itemText" />
					</View>
				</>
			)}
		</ScrollView>
	);
}

const LargeViewPointBreakpoint = "md" as const;

const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		alignItems: "center",
		paddingHorizontal: theme.gap(2),
		paddingVertical: theme.gap(4),
	},
	content: {
		width: "100%",
		maxWidth: Breakpoints.lg,
		gap: theme.gap(2),
	},
	header: {
		gap: theme.gap(3),
		width: "100%",
		maxWidth: Breakpoints.md,
		alignItems: "center",
		justifyContent: "center",
		flexDirection: { xs: "column", [LargeViewPointBreakpoint]: "row" },
	},
	artistName: {
		flex: 1,
		flexDirection: "row",
		justifyContent: "center",
	},
	avatar: { width: "100%" },
	avatarContainer: {
		aspectRatio: { xs: 1.5, sm: 1.75, [LargeViewPointBreakpoint]: 1 },
		width: { xs: "100%", [LargeViewPointBreakpoint]: undefined },
		flex: { xs: undefined, [LargeViewPointBreakpoint]: 1 },
		maxWidth: { xs: theme.gap(50), [LargeViewPointBreakpoint]: undefined },
		height: { xs: undefined, [LargeViewPointBreakpoint]: theme.gap(30) },
	},
	description: { paddingHorizontal: theme.gap(1), width: "100%" },
}));
