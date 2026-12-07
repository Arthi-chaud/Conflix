import { useMemo } from "react";
import type { MovieWithRelations } from "@/models/movie";
import { formatMovieDuration } from "@/utils/duration";
import { mkPlayerPath } from "@/utils/player-path";
import { LargeTile } from "../large-tile";

export const MovieLargeTile = ({
	movie,
	secondTitle,
	onPress,
}: (
	| {
			secondTitle: "duration";
			movie?: MovieWithRelations<"file" | "thumbnail">;
	  }
	| {
			secondTitle: "artist";
			movie?: MovieWithRelations<"artist" | "thumbnail">;
	  }
) & {
	onPress: () => void;
}) => {
	const subtitle = useMemo(() => {
		if (movie === undefined) return undefined;

		switch (secondTitle) {
			case "artist":
				return movie.artist.name;

			case "duration": {
				if (movie.file.duration === null) return null;
				return formatMovieDuration(movie.file.duration);
			}
		}
	}, [movie, secondTitle]);
	return (
		<LargeTile
			title={movie?.name}
			href={movie ? mkPlayerPath("movie", movie.id) : undefined}
			thumbnail={movie?.thumbnail}
			subtitle={subtitle}
			fallbackPoster={null}
			onPress={onPress}
		/>
	);
};
