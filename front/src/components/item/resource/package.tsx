import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { ListItem } from "../list-item";
import { Tile } from "../tile";

export const PackageItem = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	const subtitle = p
		? p.releaseDate
			? `${p.artist.name} • ${p.releaseDate.getFullYear()}`
			: p.artist.name
		: undefined;
	return (
		<ListItem
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={subtitle}
			leadingRatio="poster"
			leading={
				<Image image={p?.poster} quality="original" containerRatio="poster" />
			}
		/>
	);
};

export const PackageTile = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	return (
		<Tile
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={p?.artist.name}
			imageRatio="poster"
			image={p?.poster}
		/>
	);
};
