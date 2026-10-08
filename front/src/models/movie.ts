import * as yup from "yup";
import { ArtistSchema } from "./artist";
import { FileSchema } from "./file";
import { ImageSchema } from "./image";
import { PackageSchema } from "./package";

export const MovieTypes = ["concert", "documentary", "movie", "other"] as const;
export type MovieType = (typeof MovieTypes)[number];

export const MovieSchema = yup
	.object({
		id: yup.string().required(),
		name: yup.string().required(),
		registeredAt: yup.date().required(),
		type: yup.mixed<MovieType>().oneOf(MovieTypes).required(),
	})
	.camelCase();

export const MovieRelationsSchema = yup
	.object({
		thumbnail: ImageSchema.required().nullable(),
		package: PackageSchema.required(),
		artist: ArtistSchema.required(),
		file: FileSchema.required(),
	})
	.camelCase();

export type MovieInclude = keyof yup.InferType<typeof MovieRelationsSchema>;

export const MovieWithRelationsSchema = <
	Include extends MovieInclude | never = never,
>(
	relation: Include[],
) => MovieSchema.concat(MovieRelationsSchema.pick(relation));

export type Movie = yup.InferType<typeof MovieSchema>;
export type MovieWithRelations<Include extends MovieInclude | never = never> =
	yup.InferType<ReturnType<typeof MovieWithRelationsSchema<Include>>>;

export enum MovieSortingKey {
	AddDate = "add_date",
	Name = "name",
}
