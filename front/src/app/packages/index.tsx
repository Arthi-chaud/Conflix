import { getPackages } from "@/api/queries";
import InfiniteList from "@/components/infinite/list";
import { PackageItem } from "@/components/item/resource/package";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";

export default function PackagesList() {
	const query = getPackages({
		filters: {},
		sort: PackageSortingKey.Name,
		order: SortOrder.Asc,
		include: ["artist", "poster", "metadata", "banner", "backdrop"],
	});

	return (
		<InfiniteList query={query} render={(p) => <PackageItem package={p} />} />
	);
}
