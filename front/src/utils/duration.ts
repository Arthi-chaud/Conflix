export const formatMovieDuration = (seconds: number) => {
	if (seconds >= 3600) {
		const hours = Math.floor(seconds / 3600);
		const minutes = (seconds - hours * 3600) % 60;
		return `${hours}h${minutes}`;
	}
	if (seconds >= 60) return `${Math.floor(seconds / 60)} min`;

	return `${Math.floor(seconds)}s`;
};

export const formatProgress = (seconds: number) => {
	seconds = Math.floor(seconds);
	if (seconds < 60) {
		return `0:${seconds.toString().padStart(2, "0")}`;
	}
	let str = "";
	while (seconds >= 60) {
		str = `${(seconds % 60).toString().padStart(2, "0")}${str ? ":" + str : str}`;
		seconds = Math.floor(seconds / 60);
	}
	if (str.length) return `${seconds.toString()}:${str}`;
	return seconds.toString();
};

export const NullProgress = "--:--";
