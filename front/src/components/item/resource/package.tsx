import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { ListItem } from "../list-item";

export const PackageItem = ({
	package: p,
}: {
	package: PackageWithRelations<"poster" | "artist"> | undefined;
}) => {
	return (
		<ListItem
			href={p ? `/packages/${p.id}` : undefined}
			title={p?.name}
			subtitle={p?.artist.name}
			leadingRatio="poster"
			leading={
				<Image image={p?.poster} quality="original" containerRatio="poster" />
			}
		/>
	);
};
