import { Image } from "@/components/image";
import type { ChapterWithRelations } from "@/models/chapter";
import { Tile } from "../tile";

export const ChapterTile = ({
	chapter,
}: {
	chapter: ChapterWithRelations<"thumbnail"> | undefined;
}) => (
	<Tile
		title={chapter?.name}
		subtitle={null}
		imageRatio="thumbnail"
		//TODO:
		onPress={() => {}}
	>
		<Image
			image={chapter?.thumbnail}
			containerRatio="thumbnail"
			quality="original"
		/>
	</Tile>
);
