import { Image } from "@/components/image";
import type { ExtraWithRelations } from "@/models/extra";
import { ListItem } from "../list-item";
import { Tile } from "../tile";

export const ExtraTile = ({
	extra: e,
}: {
	extra: ExtraWithRelations<"thumbnail" | "artist" | "package"> | undefined;
}) => {
	const subtitle = e?.artist.name;
	return (
		<Tile
			//TODO: Callback on press
			title={e?.name}
			subtitle={subtitle}
			imageRatio="thumbnail"
		>
			<Image
				image={e?.thumbnail}
				quality="original"
				containerRatio="thumbnail"
			/>
		</Tile>
	);
};

export const ExtraItem = ({
	extra: e,
}: {
	extra: ExtraWithRelations<"thumbnail" | "artist" | "package"> | undefined;
}) => {
	const subtitle =
		e === undefined ? undefined : `${e.artist.name} • ${e.package.name}`;
	return (
		<ListItem
			//TODO: Callback on press
			title={e?.name}
			subtitle={subtitle}
			leadingRatio="thumbnail"
			leading={
				<Image
					image={e?.thumbnail}
					quality="original"
					containerRatio="thumbnail"
				/>
			}
		/>
	);
};
