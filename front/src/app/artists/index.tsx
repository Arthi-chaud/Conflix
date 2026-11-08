import { getArtists } from "@/api/queries";
import {
	useLayoutControl,
	useSortControl,
} from "@/components/infinite/controls";
import InfiniteView from "@/components/infinite/index";
import { ArtistItem, ArtistTile } from "@/components/item/resource/artist";
import { ArtistSortingKey } from "@/models/artist";
import { SortOrder } from "@/models/sort";

export default function ArtistsPage() {
	const [layout, layoutControl] = useLayoutControl({ default: "list" });
	const [{ sort, order }, sortControl] = useSortControl({
		defaultSort: ArtistSortingKey.Name,
		defaultOrder: SortOrder.Asc,
		sortingKeys: Object.values(ArtistSortingKey),
	});
	const query = getArtists({
		sort,
		order,
		include: ["image"],
	});

	return (
		<InfiniteView
			query={query}
			render={
				layout === "list"
					? (a) => <ArtistItem artist={a} />
					: (a) => <ArtistTile artist={a} />
			}
			layout={layout}
			controls={{ sort: sortControl, layout: layoutControl }}
		/>
	);
}
