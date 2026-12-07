import { useMemo } from "react";
import { Image } from "@/components/image";
import type { ExtraWithRelations } from "@/models/extra";
import { formatMovieDuration } from "@/utils/duration";
import { mkPlayerPath } from "@/utils/player-path";
import { ListItem } from "../list-item";
import { Tile } from "../tile";

export const ExtraTile = ({
	extra: e,
	secondTitle,
}:
	| {
			secondTitle: "duration";
			extra: ExtraWithRelations<"thumbnail" | "artist" | "file"> | undefined;
	  }
	| {
			secondTitle: "artist";
			extra: ExtraWithRelations<"thumbnail" | "artist"> | undefined;
	  }) => {
	const subtitle = useMemo(() => {
		if (!e) {
			return undefined;
		}
		switch (secondTitle) {
			case "duration": {
				if (!e.file.duration) {
					return "--:--";
				}
				return formatMovieDuration(e.file.duration);
			}

			case "artist":
				return e.artist.name;
		}
	}, [e, secondTitle]);
	return (
		<Tile
			href={e ? mkPlayerPath("extra", e?.id) : undefined}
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
			href={e ? mkPlayerPath("extra", e?.id) : undefined}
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
