import * as yup from "yup";
import { ImageSchema } from "./image";

export const ArtistSchema = yup
	.object({
		id: yup.string().required(),
		name: yup.string().required(),
		registeredAt: yup.date().required(),
	})
	.camelCase();

export const ArtistMetadataSchema = yup
	.object({
		discogsId: yup.number().required().nullable(),
		description: yup.string().required().nullable(),
	})
	.camelCase();

export type ArtistMetadata = yup.InferType<typeof ArtistMetadataSchema>;

export const ArtistRelationsSchema = yup
	.object({
		image: ImageSchema.required().nullable(),
		metadata: ArtistMetadataSchema.required(),
	})
	.camelCase();

export type ArtistInclude = keyof yup.InferType<typeof ArtistRelationsSchema>;

export const ArtistWithRelationsSchema = <
	Include extends ArtistInclude | never = never,
>(
	relation: Include[],
) => ArtistSchema.concat(ArtistRelationsSchema.pick(relation));

export type Artist = yup.InferType<typeof ArtistSchema>;
export type ArtistWithRelations<Include extends ArtistInclude | never = never> =
	yup.InferType<ReturnType<typeof ArtistWithRelationsSchema<Include>>>;

export enum ArtistSortingKey {
	AddDate = "add_date",
	Name = "name",
}

export const translateArtistSortingKey = (
	s: ArtistSortingKey,
): TranslationKey => {
	switch (s) {
		case ArtistSortingKey.AddDate: {
			return "sorting.common.addDate";
		}
		case ArtistSortingKey.Name: {
			return "sorting.artist.name";
		}
	}
};
