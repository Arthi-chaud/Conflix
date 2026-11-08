import en from "./en.json";

export default Object.entries({
	en,
}).reduce(
	(rest, [key, value]) => ({ ...rest, [key]: { translation: value } }),
	{},
);

export const Languages = ["en"] as const;
export type Language = (typeof Languages)[number];
