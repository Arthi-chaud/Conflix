import { useLocalSearchParams } from "expo-router";
import { Fragment, useMemo } from "react";
import { useTranslation } from "react-i18next";
import { ScrollView, View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getChapters, getMovies, getPackage } from "@/api/queries";
import { useInfiniteQuery, useQuery } from "@/api/query";
import { ChapterSortingKey } from "@/models/chapter";
import { MovieSortingKey } from "@/models/movie";
import { SortOrder } from "@/models/sort";
import { Text } from "@/primitives/text";
import { Breakpoints } from "@/theme";
import { BackgroundGradient } from "./background-gradient";
import { ChaptersRow } from "./chapters-row";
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
	const chapterQueries = movies.map((movie) =>
		getChapters({
			filters: { movie: movie.id },
			sort: ChapterSortingKey.StartTime,
			order: SortOrder.Asc,
			include: ["thumbnail"],
		}),
	);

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
			<ScrollView style={styles.root}>
				<Header
					package={packageData}
					stats={{ duration: singleMovieDuration }}
				/>
				<View style={styles.bodyContainer}>
					<View style={styles.body}>
						{chapterQueries?.map((q, i) => (
							<View key={i} style={styles.chapterRow}>
								<Text
									variant="thirdTitle"
									content={
										moviesData === undefined
											? undefined
											: movies.length > 1
												? movies[i].name
												: t("models.chapter_plural")
									}
								/>
								<ChaptersRow key={i} query={q} />
							</View>
						))}
					</View>
				</View>
			</ScrollView>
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
