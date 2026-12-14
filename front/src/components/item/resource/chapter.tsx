import { Image } from "@/components/image";
import type { ChapterWithRelations } from "@/models/chapter";
import { mkPlayerPath } from "@/utils/player-path";
import { Tile } from "../tile";

export const ChapterTile = ({
	chapter,
	movieId,
}: {
	chapter: ChapterWithRelations<"thumbnail"> | undefined;
	movieId: string | undefined;
}) => (
	<Tile
		title={chapter?.name}
		subtitle={null}
		imageRatio="thumbnail"
		href={
			!!chapter && !!movieId
				? mkPlayerPath("movie", movieId, chapter?.startTime)
				: undefined
		}
		onPress={() => {}}
	>
		<Image
			image={chapter?.thumbnail}
			containerRatio="thumbnail"
			quality="original"
		/>
	</Tile>
);
