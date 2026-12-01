import en from "./en.json";
import fr from "./fr.json";

export default Object.entries({
	en,
	fr,
}).reduce(
	(rest, [key, value]) => ({ ...rest, [key]: { translation: value } }),
	{},
);

export const Languages = ["en", "fr"] as const;
export type Language = (typeof Languages)[number];
