import * as yup from "yup";

export const ImageSchema = yup
	.object({
		id: yup.string().required(),
		aspectRatio: yup.number().required().nullable(),
		blurhash: yup.string().required().nullable(),
		colors: yup
			.array(
				yup
					.string()
					.required()
					.transform((color: string) => {
						const afterHash = color.slice(1);
						return `#${afterHash.padStart(6, "0")}`;
					}),
			)
			.required()
			.nullable(),
	})
	.camelCase();

export type Image = yup.InferType<typeof ImageSchema>;

export type ImageQuality = "original";
