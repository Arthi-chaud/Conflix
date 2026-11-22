import { useLocalSearchParams } from "expo-router";
import { useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getChapters, getExtras, getMovies, getPackage } from "@/api/queries";
import { useInfiniteQuery, useQuery } from "@/api/query";
import { Infinite } from "@/components/infinite";
import { InfiniteRow } from "@/components/infinite/row";
import { ChapterTile } from "@/components/item/resource/chapter";
import { ExtraTile } from "@/components/item/resource/extra";
import { ChapterSortingKey, type ChapterWithRelations } from "@/models/chapter";
import { ExtraSortingKey, type ExtraWithRelations } from "@/models/extra";
import { type Movie, MovieSortingKey } from "@/models/movie";
import { SortOrder } from "@/models/sort";
import { Breakpoints } from "@/theme";
import { BackgroundGradient } from "./background-gradient";
import { Header } from "./header";

export function PackagePage() {
	const { id: packageId } = useLocalSearchParams<{ id: string }>();
	const { data: packageData } = useQuery(
		getPackage(packageId, [
			"artist",
			"poster",
			"metadata",
			"banner",
			"backdrop",
		]),
	);
	const { data: moviesData } = useInfiniteQuery(
		getMovies({
			filters: { package: packageId },
			sort: MovieSortingKey.Name,
			order: SortOrder.Asc,
			include: ["artist", "thumbnail", "file"],
		}),
	);
	const movies = moviesData?.pages.flat() ?? [];
	const extrasQuery = getExtras({
		filters: { package: packageId },
		sort: ExtraSortingKey.Index,
		order: SortOrder.Asc,
		include: ["thumbnail", "artist"],
	});

	const singleMovieDuration = useMemo(() => {
		const firstPage = moviesData?.pages.at(0);
		if (!firstPage) {
			return undefined;
		}
		if (firstPage.length !== 1) {
			return null;
		}
		return firstPage[0].file.duration;
	}, [moviesData]);

	return (
		<>
			<BackgroundGradient image={packageData?.poster} />
			<View style={styles.root}>
				{/* @ts-expect-error */}
				<Infinite
					header={
						<View style={{ flexDirection: "row" }}>
							{/* NOTE: not sure why that style the issue */}
							<Header
								package={packageData}
								stats={{ duration: singleMovieDuration }}
							/>
						</View>
					}
					{...(!moviesData || movies.length === 0 //NOTE: When loading movies or extra-only
						? {
								layout: "grid",
								query: extrasQuery,
								//TODO: Second title
								render: (
									e: ExtraWithRelations<"thumbnail" | "artist"> | undefined,
								) => (
									<ExtraTile
										extra={e ? { ...e, package: packageData! } : undefined}
									/>
								),
							}
						: movies.length === 1
							? {
									layout: "grid",
									query: getChapters({
										filters: { movie: movies[0].id },
										sort: ChapterSortingKey.StartTime,
										order: SortOrder.Asc,
										include: ["thumbnail"],
									}),
									render: (
										c: ChapterWithRelations<"thumbnail"> | undefined,
									) => <ChapterTile chapter={c} />,
								}
							: {
									layout: "list",
									query: getMovies({
										filters: { package: packageId },
										sort: MovieSortingKey.Name,
										order: SortOrder.Asc,
										include: [],
									}),
									render: (m: Movie | undefined) =>
										m && (
											<InfiniteRow
												render={(c) => <ChapterTile chapter={c} />}
												query={getChapters({
													filters: { movie: m.id },
													sort: ChapterSortingKey.StartTime,
													order: SortOrder.Asc,
													include: ["thumbnail"],
												})}
											/>
										),
								})}
					footer={
						//NOTE: Display extra row if has at least one movie
						packageData && (!moviesData || movies.length !== 0) ? (
							<InfiniteRow
								query={extrasQuery}
								//TODO: subtitle
								render={(e) => (
									<ExtraTile
										extra={e ? { ...e, package: packageData } : undefined}
									/>
								)}
							/>
						) : undefined
					}
				/>
			</View>
		</>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: { flex: 1 },
	bodyContainer: {
		flex: 1,
		alignItems: "center",
		paddingBottom: theme.gap(3),
		paddingHorizontal: theme.gap(2),
	},
	body: {
		gap: theme.gap(3),
		width: "100%",
		maxWidth: Breakpoints.lg,
	},
	chapterRow: { gap: theme.gap(1) },
}));
