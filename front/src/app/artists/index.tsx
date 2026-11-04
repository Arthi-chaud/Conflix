import { getArtists } from "@/api/queries";
import InfiniteView from "@/components/infinite";
import { ArtistItem } from "@/components/item/resource/artist";
import { ArtistSortingKey } from "@/models/artist";
import { SortOrder } from "@/models/sort";

export default function ArtistsPage() {
	const query = getArtists({
		sort: ArtistSortingKey.Name,
		order: SortOrder.Asc,
		include: ["image"],
	});

	return (
		<InfiniteView
			query={query}
			render={(a) => <ArtistItem artist={a} />}
			layout="list"
		/>
	);
}
