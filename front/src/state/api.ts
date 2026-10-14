import { atom, useAtomValue } from "jotai";
import type { Api } from "@/api/api";

export const apiAtom = atom<Api>();

export const useApi_ = (): Api | null => useAtomValue(apiAtom) ?? null;
export const useApi = (): Api => {
	const api = useApi_();
	if (api === null) {
		throw new Error("Api atom is not set");
	}
	return api;
};
