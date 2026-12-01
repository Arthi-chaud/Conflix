import i18next from "i18next";
import { atom } from "jotai";
import type { Language } from "@/translations";
import { atomWithMMKV } from "./store";

export const LanguageKey = "lang";

export const languagePreference = atom<Language, [Language], void>(
	(get) => get(_languagePreference),
	(_, set, lng) => {
		i18next.changeLanguage(lng);
		set(_languagePreference, lng);
	},
);

const _languagePreference = atomWithMMKV<Language>(LanguageKey, "en");
