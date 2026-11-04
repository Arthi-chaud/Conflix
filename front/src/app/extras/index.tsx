import { getExtras } from "@/api/queries";
import InfiniteView from "@/components/infinite";
import { ExtraItem } from "@/components/item/resource/extra";
import { ExtraSortingKey } from "@/models/extra";
import { SortOrder } from "@/models/sort";

export default function ExtrasPage() {
	const query = getExtras({
		filters: {},
		sort: ExtraSortingKey.Name,
		order: SortOrder.Asc,
		include: ["thumbnail", "artist", "package"],
	});

	return (
		<InfiniteView
			query={query}
			render={(p) => <ExtraItem extra={p} />}
			layout="list"
		/>
	);
}
