import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { ListItem } from "../list-item";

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
