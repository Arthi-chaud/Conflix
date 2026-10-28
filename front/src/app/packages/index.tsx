import { LegendList } from "@legendapp/list/react-native";
import { useMemo } from "react";
import { getPackages } from "@/api/queries";
import { useInfiniteQuery } from "@/api/query";
import { PackageItem } from "@/components/item/resource/package";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";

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
		<LegendList
			style={{ flex: 1 }}
			data={packages}
			renderItem={({ item }) => <PackageItem package={item} />}
			keyExtractor={(item) => item.id}
			recycleItems={true}
			onEndReached={() => hasNextPage && fetchNextPage()}
		/>
	);
}
