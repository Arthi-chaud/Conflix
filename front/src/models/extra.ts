import * as yup from "yup";
import { ArtistSchema } from "./artist";
import { FileSchema } from "./file";
import { ImageSchema } from "./image";
import { PackageSchema } from "./package";

export const ExtraTypes = [
	"trailer",
	"interview",
	"behind_the_scenes",
	"music_video",
	"alternate_view",
	"backdrops",
	"performance",
	"other",
] as const;
export type ExtraType = (typeof ExtraTypes)[number];

export const ExtraSchema = yup
	.object({
		id: yup.string().required(),
		name: yup.string().required(),
		registeredAt: yup.date().required(),
		index: yup.number().required().nullable(),
		type: yup.mixed<ExtraType>().oneOf(ExtraTypes).required(),
	})
	.camelCase();

export const ExtraRelationsSchema = yup
	.object({
		thumbnail: ImageSchema.required().nullable(),
		package: PackageSchema.required(),
		artist: ArtistSchema.required(),
		file: FileSchema.required(),
	})
	.camelCase();

export type ExtraInclude = keyof yup.InferType<typeof ExtraRelationsSchema>;

export const ExtraWithRelationsSchema = <
	Include extends ExtraInclude | never = never,
>(
	relation: Include[],
) => ExtraSchema.concat(ExtraRelationsSchema.pick(relation));

export type Extra = yup.InferType<typeof ExtraSchema>;
export type ExtraWithRelations<Include extends ExtraInclude | never = never> =
	yup.InferType<ReturnType<typeof ExtraWithRelationsSchema<Include>>>;

export enum ExtraSortingKey {
	AddDate = "add_date",
	Name = "name",
	Index = "index",
}

export const translateExtraSortingKey = (
	s: ExtraSortingKey,
): TranslationKey => {
	switch (s) {
		case ExtraSortingKey.AddDate: {
			return "sorting.common.addDate";
		}
		case ExtraSortingKey.Name: {
			return "sorting.common.title";
		}
		case ExtraSortingKey.Index: {
			return "sorting.extra.index";
		}
	}
};

export const translateExtraType = (t: ExtraType): TranslationKey => {
	switch (t) {
		case "behind_the_scenes": {
			return `extras.type.behindTheScenes`;
		}
		case "alternate_view": {
			return `extras.type.alternateView`;
		}
		case "music_video": {
			return `extras.type.musicVideo`;
		}
		default: {
			return `extras.type.${t}`;
		}
	}
};
