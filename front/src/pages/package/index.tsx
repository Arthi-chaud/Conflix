import { useLocalSearchParams } from "expo-router";
import { useMemo, useRef } from "react";
import { useTranslation } from "react-i18next";
import { ScrollView, useWindowDimensions, View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getChapters, getExtras, getMovies, getPackage } from "@/api/queries";
import { useInfiniteQuery, useQuery } from "@/api/query";
import { Infinite } from "@/components/infinite";
import { InfiniteRow } from "@/components/infinite/row";
import { ChapterTile } from "@/components/item/resource/chapter";
import { ExtraTile } from "@/components/item/resource/extra";
import { SectionHeader } from "@/components/section-header";
import { ChapterSortingKey, type ChapterWithRelations } from "@/models/chapter";
import { ExtraSortingKey, type ExtraWithRelations } from "@/models/extra";
import { type Movie, MovieSortingKey } from "@/models/movie";
import { SortOrder } from "@/models/sort";
import { Text } from "@/primitives/text";
import { BaseTheme, Breakpoints, getBreakpoint } from "@/theme";
import { BackgroundGradient } from "./background-gradient";
import { Header } from "./header";

export function PackagePage() {
	const { t } = useTranslation();
	const { id: packageId } = useLocalSearchParams<{ id: string }>();
	const { data: packageData } = useQuery(
		getPackage(packageId, [
			"artist",
			"poster",
			"metadata",
			"banner",
			"backdrop",
			"metadata",
		]),
	);
	const moviesQuery = getMovies({
		filters: { package: packageId },
		sort: MovieSortingKey.Name,
		order: SortOrder.Asc,
		include: ["thumbnail", "file"],
	});
	const { data: moviesData } = useInfiniteQuery(moviesQuery);
	const movies = moviesData?.pages.flat() ?? [];
	const extrasQuery = getExtras({
		filters: { package: packageId },
		sort: ExtraSortingKey.Index,
		order: SortOrder.Asc,
		include: ["thumbnail", "artist", "file"],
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
	const r = useRef<ScrollView>();
	const dims = useWindowDimensions();
	const gridCols = useMemo(() => {
		const bp = getBreakpoint(dims.width);
		return BaseTheme.layout.grid.columnCount[bp] - (bp === "xs" ? 0 : 1);
	}, [dims.width]);

	return (
		<>
			<BackgroundGradient image={packageData?.poster} />
			<ScrollView
				style={styles.root}
				ref={r}
				contentContainerStyle={styles.body}
			>
				{/* @ts-expect-error */}
				<Infinite
					scrollRef={r}
					numColumns={gridCols}
					style={styles.content}
					//TODO: apply padding
					header={
						<View style={{ flexDirection: "row" }}>
							<Header
								package={packageData}
								stats={{
									duration: singleMovieDuration,
									moviesCount: !moviesData ? undefined : movies.length,
								}}
							/>
						</View>
					}
					{...(!moviesData || movies.length === 0 //NOTE: When loading movies or extra-only
						? {
								layout: "grid",
								query: extrasQuery,
								render: (
									e:
										| ExtraWithRelations<"thumbnail" | "artist" | "file">
										| undefined,
								) => <ExtraTile extra={e} secondTitle="duration" />,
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
									query: moviesQuery,
									numColumns: 1,
									divider: false,
									render: (m: Movie | undefined) =>
										m && (
											<>
												<SectionHeader title={m.name} />
												<InfiniteRow
													render={(c) => <ChapterTile chapter={c} />}
													query={getChapters({
														filters: { movie: m.id },
														sort: ChapterSortingKey.StartTime,
														order: SortOrder.Asc,
														include: ["thumbnail"],
													})}
												/>
											</>
										),
								})}
					footer={
						<>
							{
								//NOTE: Display extra row if has at least one movie
								packageData && (!moviesData || movies.length !== 0) ? (
									<>
										<InfiniteRow
											header={
												<SectionHeader title={t("models.extra_plural")} />
											}
											query={extrasQuery}
											render={(e) => (
												<ExtraTile extra={e} secondTitle="duration" />
											)}
										/>
									</>
								) : (
									<View />
								)
							}
							{packageData?.metadata.description === null ? (
								<View />
							) : (
								<>
									<SectionHeader
										title={
											!packageData ? undefined : t("package.descriptionSection")
										}
									/>
									<View style={styles.description}>
										<Text
											content={packageData?.metadata.description}
											variant="itemText"
										/>
									</View>
								</>
							)}
						</>
					}
				/>
			</ScrollView>
		</>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: { flex: 1 },
	body: {
		gap: theme.gap(3),
		width: "100%",
		alignItems: "center",
		paddingBottom: theme.gap(2),
	},
	content: {
		width: "100%",
		maxWidth: Breakpoints.lg,
	},
	description: { paddingHorizontal: theme.gap(2) },
}));
