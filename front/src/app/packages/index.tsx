import { getPackages } from "@/api/queries";

import {
	useLayoutControl,
	useSortControl,
} from "@/components/infinite/controls";
import InfiniteView from "@/components/infinite/index";
import {
	PackageItem,
	PackageLargeTile,
	PackageTile,
} from "@/components/item/resource/package";
import {
	PackageSortingKey,
	translatePackageSortingKey,
} from "@/models/package";
import { SortOrder } from "@/models/sort";

export default function PackagesPage() {
	const [layout, layoutControl] = useLayoutControl({
		default: "grid",
		allowLargeGrid: true,
	});
	const [{ sort, order }, sortControl] = useSortControl({
		defaultSort: PackageSortingKey.Name,
		defaultOrder: SortOrder.Asc,
		translate: translatePackageSortingKey,
		sortingKeys: Object.values(PackageSortingKey),
	});
	const query = getPackages({
		filters: {},
		sort,
		order,
		include: ["artist", "poster", "metadata", "banner", "backdrop"],
	});
	return (
		<InfiniteView
			query={query}
			render={
				layout === "list"
					? (p) => <PackageItem package={p} />
					: layout === "large-grid"
						? (p) => <PackageLargeTile package={p} />
						: (p) => <PackageTile package={p} />
			}
			layout={layout}
			controls={{ layout: layoutControl, sort: sortControl }}
		/>
	);
}
