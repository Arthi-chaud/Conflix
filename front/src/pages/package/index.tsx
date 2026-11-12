import { useLocalSearchParams } from "expo-router";
import { useMemo } from "react";
import { ScrollView } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getMovies, getPackage } from "@/api/queries";
import { useInfiniteQuery, useQuery } from "@/api/query";
import { MovieSortingKey } from "@/models/movie";
import { SortOrder } from "@/models/sort";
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
		<ScrollView style={styles.root}>
			<BackgroundGradient image={packageData?.poster} />
			<Header package={packageData} stats={{ duration: singleMovieDuration }} />
		</ScrollView>
	);
}

const styles = StyleSheet.create(() => ({
	root: { flex: 1 },
}));
