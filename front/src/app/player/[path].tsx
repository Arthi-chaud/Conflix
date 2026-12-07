import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useEffect } from "react";
import { useVideoPlayer, VideoView } from "react-native-video";
import { getExtra, getMovie, getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";
import type { Artist } from "@/models/artist";
import type { File } from "@/models/file";
import type { Image } from "@/models/image";
import type { Package } from "@/models/package";
import { showErrorToast } from "@/primitives/toast";
import { useApi } from "@/state/api";
import { parsePlayerPathSegment } from "@/utils/player-path";

export default function PlayerPage() {
	const { path } = useLocalSearchParams<{ path: string }>();
	const { err, ok } = parsePlayerPathSegment(path);
	const router = useRouter();

	useEffect(() => {
		if (err !== undefined) {
			showErrorToast({ text: err });
			if (router.canGoBack()) {
				router.back();
			} else {
				router.replace("/");
			}
		}
	}, [err]);

	if (err !== undefined) {
		return null;
	}
	return <Player video={ok} />;
}

type Props = {
	video: NonNullable<ReturnType<typeof parsePlayerPathSegment>["ok"]>;
};

const useVideo = (props: Props["video"]) => {
	const { data: video } = useQuery<{
		name: string;
		file: File;
		artist: Artist;
		package: Package;
		thumbnail: Image | null;
	}>(
		props.type === "movie"
			? getMovie(props.uuid, ["artist", "file", "package", "thumbnail"])
			: getExtra(props.uuid, ["artist", "file", "package", "thumbnail"]),
	);
	const { data: pkg } = useQuery(
		getPackage(video?.package.id ?? "", ["poster"]),
		{
			enabled: !!video,
		},
	);
	const artist = video?.artist;
	const file = video?.file;
	return { video, artist, file, pkg };
};

const Player = (props: Props) => {
	const { video, artist, file, pkg } = useVideo(props.video);
	const api = useApi();
	const playerHandle = useVideoPlayer({ uri: "", initializeOnCreation: false });
	useEffect(() => {
		if (file !== undefined) {
			const image =
				props.video.type === "movie"
					? pkg?.poster
					: (video?.thumbnail ?? pkg?.poster);
			playerHandle.showNotificationControls = true;
			playerHandle
				.initialize()
				.then(() =>
					playerHandle.replaceSourceAsync({
						uri: api.getStreamUrl(file.path!, "direct"),
						metadata: {
							title: video?.name,
							subtitle: artist?.name,
							imageUri: image ? api.getImageUrl(image, "original") : undefined,
						},
					}),
				)
				.then(() => playerHandle.play());
		}
	});
	return (
		<>
			<Stack.Screen
				options={{
					headerShown: false,
					contentStyle: { backgroundColor: "black" },
				}}
			/>
			<VideoView player={playerHandle} style={{ flex: 1 }} />
		</>
	);
};
