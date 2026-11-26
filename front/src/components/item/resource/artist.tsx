import { Image } from "@/components/image";
import type { ArtistWithRelations } from "@/models/artist";
import { ListItem } from "../list-item";
import { Tile } from "../tile";

export const ArtistItem = ({
	artist: a,
}: {
	artist: ArtistWithRelations<"image"> | undefined;
}) => {
	return (
		<ListItem
			href={a ? `/artists/${a.id}` : undefined}
			title={a?.name}
			subtitle={null}
			leadingRatio="avatar"
			leading={
				<Image image={a?.image} quality="original" containerRatio="avatar" />
			}
		/>
	);
};

export const ArtistTile = ({
	artist: a,
}: {
	artist: ArtistWithRelations<"image"> | undefined;
}) => {
	return (
		<Tile
			href={a ? `/artists/${a.id}` : undefined}
			title={a?.name}
			subtitle={null}
			imageRatio="avatar"
		>
			<Image image={a?.image} quality="original" containerRatio="avatar" />
		</Tile>
	);
};
