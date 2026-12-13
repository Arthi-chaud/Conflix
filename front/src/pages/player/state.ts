import { atom } from "jotai";

export const isPlayingAtom = atom(false);

export const progressAtom = atom(0);
export const requestedProgressAtom = atom<number | null>(null);
