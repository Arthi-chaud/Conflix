import { atom, useSetAtom } from "jotai";
import { useEffect } from "react";
import type { Image } from "@/models/image";

const DefaultColors: [string, string, string, string, string] = [
	"transparent",
	"transparent",
	"transparent",
	"transparent",
	"transparent",
];
export const backgroundGradientColors = atom(DefaultColors);

export const useImageColorGradient = (image: Image | null | undefined) => {
	const setBackgroundGradientColors = useSetAtom(backgroundGradientColors);
	useEffect(() => {
		if (image === undefined) {
			return;
		}
		if (image === null || image.colors === null || image.colors.length !== 5) {
			setBackgroundGradientColors(DefaultColors);
		} else {
			setBackgroundGradientColors(image.colors as typeof DefaultColors);
		}
	}, [image, setBackgroundGradientColors]);
};
