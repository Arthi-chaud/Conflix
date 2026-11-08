import type {
	CustomTypeOptions,
	KeysBuilderWithoutReturnObjects,
} from "i18next";
import type en from "@/translations/en.json";

declare module "i18next" {
	interface CustomTypeOptions {
		defaultNS: "translation";
		returnNull: false;
		returnObjects: false;
		resources: {
			translation: typeof en;
		};
	}
}

declare global {
	// https://github.com/i18next/i18next/blob/master/typescript/t.d.ts
	type TranslationKey = KeysBuilderWithoutReturnObjects<
		CustomTypeOptions["resources"]["translation"]
	>;

	type Translator = (key: TranslationKey) => string;
}
