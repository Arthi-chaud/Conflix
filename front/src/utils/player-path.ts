export const mkPlayerPath = (
	type: "movie" | "extra",
	uuid: string,
	start_time?: number,
): `/player/${string}` => {
	const path = `/player/${type}:${uuid}` as const;
	if (start_time !== undefined) {
		return `${path}?s=${start_time}`;
	}
	return path;
};

export const parsePlayerPathSegment = (path: string, s: string | undefined) => {
	const parts = path.split(":");
	if (parts.length !== 2) {
		return { err: "Invalid path", ok: undefined } as const;
	}
	const [type_, uuid] = parts;
	if (type_ !== "movie" && type_ !== "extra") {
		return { err: "Invalid video type in path", ok: undefined } as const;
	}
	let start_time = undefined as number | undefined;
	if (s !== undefined) {
		start_time = parseFloat(s);
		if (isNaN(start_time)) {
			return { err: "Invalid start time", ok: undefined } as const;
		}
	}
	return { ok: { type: type_, uuid, start_time }, err: undefined };
};
