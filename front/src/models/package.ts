import * as yup from "yup";
import { ArtistSchema } from "./artist";
import { ImageSchema } from "./image";

export const PackageSchema = yup
	.object({
		id: yup.string().required(),
		name: yup.string().required(),
		registeredAt: yup.date().required(),
		releaseDate: yup.date().required().nullable(),
	})
	.camelCase();

export const PackageMetadataSchema = yup
	.object({
		tmdbId: yup.number().required().nullable(),
		description: yup.string().nullable().default(null), //TODO: allow empty strings
		tagline: yup.string().required().nullable(),
		rating: yup.number().required().nullable(),
	})
	.camelCase();

export type PackageMetadata = yup.InferType<typeof PackageMetadataSchema>;

export const PackageRelationsSchema = yup
	.object({
		poster: ImageSchema.required().nullable(),
		banner: ImageSchema.required().nullable(),
		logo: ImageSchema.required().nullable(),
		backdrop: ImageSchema.required().nullable(),
		metadata: PackageMetadataSchema.required(),
		artist: ArtistSchema.required(),
	})
	.camelCase();

export type PackageInclude = keyof yup.InferType<typeof PackageRelationsSchema>;

export const PackageWithRelationsSchema = <
	Include extends PackageInclude | never = never,
>(
	relation: Include[],
) => PackageSchema.concat(PackageRelationsSchema.pick(relation));

export type Package = yup.InferType<typeof PackageSchema>;
export type PackageWithRelations<
	Include extends PackageInclude | never = never,
> = yup.InferType<ReturnType<typeof PackageWithRelationsSchema<Include>>>;

export enum PackageSortingKey {
	AddDate = "add_date",
	ReleaseDate = "release_date",
	Name = "name",
}

export const translatePackageSortingKey = (
	s: PackageSortingKey,
): TranslationKey => {
	switch (s) {
		case PackageSortingKey.AddDate: {
			return "sorting.common.addDate";
		}
		case PackageSortingKey.ReleaseDate: {
			return "sorting.package.releaseDate";
		}
		case PackageSortingKey.Name: {
			return "sorting.common.title";
		}
	}
};
