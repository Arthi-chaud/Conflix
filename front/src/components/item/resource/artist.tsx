import { Image } from "@/components/image";
import type { ArtistWithRelations } from "@/models/artist";
import { ListItem } from "../list-item";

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
			leadingRatio="square"
			leading={
				<Image image={a?.image} quality="original" containerRatio="avatar" />
			}
		/>
	);
};
