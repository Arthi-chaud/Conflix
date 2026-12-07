export const mkPlayerPath = (
	type: "movie" | "extra",
	uuid: string,
): `/player/${string}` => {
	return `/player/${type}:${uuid}`;
};

export const parsePlayerPathSegment = (s: string) => {
	const parts = s.split(":");
	if (parts.length !== 2) {
		return { err: "Invalid path", ok: undefined } as const;
	}
	const [type_, uuid] = parts;
	if (type_ !== "movie" && type_ !== "extra") {
		return { err: "Invalid video type in path", ok: undefined } as const;
	}
	return { ok: { type: type_, uuid }, err: undefined };
};
