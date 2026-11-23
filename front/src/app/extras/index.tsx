import { getExtras } from "@/api/queries";
import {
	useSortControl,
	useTypeFilterControl,
} from "@/components/infinite/controls";
import InfiniteView from "@/components/infinite/index";
import { ExtraTile } from "@/components/item/resource/extra";
import {
	ExtraSortingKey,
	ExtraTypes,
	translateExtraSortingKey,
	translateExtraType,
} from "@/models/extra";
import { SortOrder } from "@/models/sort";

export default function ExtrasPage() {
	const [typeFilter, filterControl] = useTypeFilterControl({
		types: ExtraTypes,
		translate: translateExtraType,
	});

	const [{ sort, order }, sortControl] = useSortControl({
		defaultSort: ExtraSortingKey.Name,
		defaultOrder: SortOrder.Asc,
		translate: translateExtraSortingKey,
		sortingKeys: Object.values(ExtraSortingKey),
	});
	const query = getExtras({
		filters: { extra_type: typeFilter ?? undefined },
		sort,
		order,
		include: ["thumbnail", "artist", "package"],
	});

	return (
		<InfiniteView
			query={query}
			render={(p) => <ExtraTile extra={p} secondTitle="artist" />}
			controls={{ filter: filterControl, sort: sortControl }}
			layout="grid"
		/>
	);
}
