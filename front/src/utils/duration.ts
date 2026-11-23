export const formatMovieDuration = (seconds: number) => {
	if (seconds >= 3600) {
		const hours = Math.floor(seconds / 3600);
		const minutes = (seconds - hours * 3600) % 60;
		return `${hours}h${minutes}`;
	}
	return `${Math.floor(seconds / 60)} min`;
};
