import * as yup from "yup";

export const VideoQualities = [
	"8k",
	"4k",
	"2k",
	"1080p",
	"720p",
	"576p",
	"480p",
	"360p",
	"240p",
	"other",
] as const;
export type VideoQuality = (typeof VideoQualities)[number];

export const FileSchema = yup
	.object({
		id: yup.string().required(),
		quality: yup
			.mixed<VideoQuality>()
			.oneOf(VideoQualities)
			.required()
			.nullable(),
		duration: yup.number().required().nullable(),
		path: yup.string().required().nullable(),
		registeredAt: yup.date().required(),
	})
	.camelCase();

export type File = yup.InferType<typeof FileSchema>;
