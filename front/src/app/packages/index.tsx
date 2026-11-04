import { getPackages } from "@/api/queries";
import InfiniteView from "@/components/infinite";
import { PackageItem } from "@/components/item/resource/package";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";

export default function PackagesPage() {
	const query = getPackages({
		filters: {},
		sort: PackageSortingKey.Name,
		order: SortOrder.Asc,
		include: ["artist", "poster", "metadata", "banner", "backdrop"],
	});

	return (
		<InfiniteView
			query={query}
			render={(p) => <PackageItem package={p} />}
			layout="list"
		/>
	);
}
