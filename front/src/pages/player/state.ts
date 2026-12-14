import { atom } from "jotai";

export const isPlayingAtom = atom(false);

export const progressAtom = atom<number | null>(null); // null means playback has not started yet
export const requestedProgressAtom = atom<number | null>(null);
