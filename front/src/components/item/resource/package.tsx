import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { LargeTile } from "../large-tile";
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
		>
			<Image image={p?.poster} quality="original" containerRatio="poster" />
		</Tile>
	);
};

export const PackageLargeTile = ({
	package: p,
	backdropFallback,
}: {
	package:
		| PackageWithRelations<"banner" | "backdrop" | "poster" | "artist">
		| undefined;
	backdropFallback?: boolean;
}) => {
	return (
		<LargeTile
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={p?.artist.name}
			thumbnail={backdropFallback ? (p?.banner ?? p?.backdrop) : p?.banner}
			fallbackPoster={p?.poster}
		/>
	);
};
