import { createStore } from "jotai";
import { atomWithStorage, createJSONStorage } from "jotai/utils";
import { createMMKV } from "react-native-mmkv";

export const store = createStore();

// https://github.com/margelo/react-native-mmkv/blob/main/docs/WRAPPER_JOTAI.md
const mmkvStorage = createMMKV({ id: "conflix" });

function getItem(key: string): string | null {
	const value = mmkvStorage.getString(key);
	return value ? value : null;
}

function setItem(key: string, value: string): void {
	mmkvStorage.set(key, value);
}

function removeItem(key: string): void {
	mmkvStorage.remove(key);
}

function subscribe(
	key: string,
	callback: (value: string | null) => void,
): () => void {
	const listener = (changedKey: string) => {
		if (changedKey === key) {
			callback(getItem(key));
		}
	};

	const { remove } = mmkvStorage.addOnValueChangedListener(listener);

	return () => {
		remove();
	};
}

export const atomWithMMKV = <T>(key: string, initialValue: T) =>
	atomWithStorage<T>(
		key,
		initialValue,
		createJSONStorage<T>(() => ({
			getItem,
			setItem,
			removeItem,
			subscribe,
		})),
		{ getOnInit: true },
	);
