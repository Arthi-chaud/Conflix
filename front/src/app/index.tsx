import { DarkTheme, DefaultTheme, ThemeProvider } from "expo-router";
import { Text, useColorScheme, View } from "react-native";
import { getPackages } from "@/api/queries";
import { useInfiniteQuery } from "@/api/query";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";

export default function TabLayout() {
	const colorScheme = useColorScheme();
	const packages = useInfiniteQuery(
		getPackages({
			sort: PackageSortingKey.Name,
			order: SortOrder.Asc,
			filters: {},
			include: ["artist", "poster", "metadata"],
		}),
	);
	return (
		<ThemeProvider value={colorScheme === "dark" ? DarkTheme : DefaultTheme}>
			{packages.data?.pages.flatMap((page) =>
				page.map((p) => (
					<Text
						key={p.id}
					>{`${p.name} by ${p.artist.name} (has poster: ${p.poster !== null}). Desc: ${p.metadata.description}`}</Text>
				)),
			)}
			<View />
		</ThemeProvider>
	);
}
