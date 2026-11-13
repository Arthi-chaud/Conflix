import * as yup from "yup";
import { ImageSchema } from "./image";
import { MovieSchema } from "./movie";

export const ChapterSchema = yup
	.object({
		id: yup.string().required(),
		name: yup.string().required(),
		startTime: yup.number().required(),
		endTime: yup.number().required(),
	})
	.camelCase();

export type Chapter = yup.InferType<typeof ChapterSchema>;

export const ChapterRelationsSchema = yup
	.object({
		movie: MovieSchema.required(),
		thumbnail: ImageSchema.required().nullable(),
	})
	.camelCase();

export type ChapterInclude = keyof yup.InferType<typeof ChapterRelationsSchema>;

export const ChapterWithRelationsSchema = <
	Include extends ChapterInclude | never = never,
>(
	relation: Include[],
) => ChapterSchema.concat(ChapterRelationsSchema.pick(relation));

export type ChapterWithRelations<
	Include extends ChapterInclude | never = never,
> = yup.InferType<ReturnType<typeof ChapterWithRelationsSchema<Include>>>;

export enum ChapterSortingKey {
	StartTime = "start_time",
}
