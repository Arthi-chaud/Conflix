import { getPackages } from "@/api/queries";
import { useLayoutControl } from "@/components/infinite/controls";
import InfiniteView from "@/components/infinite/index";
import { PackageItem, PackageTile } from "@/components/item/resource/package";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";

export default function PackagesPage() {
	const query = getPackages({
		filters: {},
		sort: PackageSortingKey.Name,
		order: SortOrder.Asc,
		include: ["artist", "poster", "metadata", "banner", "backdrop"],
	});
	const [layout, layoutControl] = useLayoutControl({ default: "grid" });
	return (
		<InfiniteView
			query={query}
			render={
				layout === "list"
					? (p) => <PackageItem package={p} />
					: (p) => <PackageTile package={p} />
			}
			layout={layout}
			controls={{ layout: layoutControl }}
		/>
	);
}
