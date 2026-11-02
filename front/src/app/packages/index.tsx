import { LegendList } from "@legendapp/list/react-native";
import { useMemo } from "react";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { getPackages } from "@/api/queries";
import { useInfiniteQuery } from "@/api/query";
import { PackageItem } from "@/components/item/resource/package";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";
import { Divider } from "@/primitives/divider";

const List = withUnistyles(LegendList);

export default function PackagesList() {
	const {
		data: packagesData,
		fetchNextPage,
		hasNextPage,
	} = useInfiniteQuery(
		getPackages({
			filters: {},
			sort: PackageSortingKey.Name,
			order: SortOrder.Asc,
			include: ["artist", "poster", "metadata", "banner", "backdrop"],
		}),
	);
	const packages = useMemo(
		() => packagesData?.pages.flatMap((p) => p) ?? [],
		[packagesData],
	);

	return (
		<List
			style={styles.root}
			data={packages}
			renderItem={({ item }) => <PackageItem package={item} />}
			keyExtractor={(item) => item.id}
			ItemSeparatorComponent={() => <Divider h withInsets />}
			recycleItems={true}
			onEndReached={() => hasNextPage && fetchNextPage()}
		/>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		padding: theme.gap(1),
	},
}));
