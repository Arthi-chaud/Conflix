import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useAtom, useAtomValue } from "jotai";
import { useEffect } from "react";
import { useEvent, useVideoPlayer, VideoView } from "react-native-video";
import { getExtra, getMovie, getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";
import type { Artist } from "@/models/artist";
import type { File } from "@/models/file";
import type { Image } from "@/models/image";
import type { Package } from "@/models/package";
import { Controls } from "@/pages/player/controls";
import {
	isPlayingAtom,
	progressAtom,
	requestedProgressAtom,
} from "@/pages/player/state";
import { showErrorToast } from "@/primitives/toast";
import { useApi } from "@/state/api";
import { store } from "@/state/store";
import { parsePlayerPathSegment } from "@/utils/player-path";

export default function PlayerPage() {
	const { path, s } = useLocalSearchParams<{ path: string; s?: string }>();
	const { err, ok } = parsePlayerPathSegment(path, s);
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
	const requestedProgress = useAtomValue(requestedProgressAtom);
	const [isPlaying, setIsPlaying] = useAtom(isPlayingAtom);
	const { video, artist, file, pkg } = useVideo(props.video);
	const api = useApi();
	const router = useRouter();
	const playerHandle = useVideoPlayer({ uri: "", initializeOnCreation: false });
	useEvent(playerHandle, "onPlaybackStateChange", (s) => {
		if (!s.isBuffering) {
			setIsPlaying(s.isPlaying);
		}
	});
	useEvent(playerHandle, "onProgress", ({ currentTime }) => {
		store.set(progressAtom, currentTime);
		store.set(requestedProgressAtom, null);
	});

	useEvent(playerHandle, "onEnd", () => {
		if (router.canGoBack()) {
			router.back();
		} else {
			router.replace("/");
		}
	});
	useEffect(() => {
		if (isNaN(playerHandle.currentTime) || !playerHandle.currentTime) {
			return;
		}
		!isPlaying ? playerHandle.pause() : playerHandle.play();
	}, [isPlaying]);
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
				.then(() => {
					if (props.video.start_time) {
						playerHandle.seekTo(props.video.start_time);
					}
					playerHandle.play();
					setIsPlaying(true);
				});
		}
		return () => {
			setIsPlaying(false);
			store.set(requestedProgressAtom, null);
			store.set(progressAtom, null);
		};
	}, [video]);
	useEffect(() => {
		if (requestedProgress !== null) {
			playerHandle.seekTo(requestedProgress);
		}
	}, [requestedProgress]);
	return (
		<>
			<Stack.Screen
				options={{
					headerShown: false,
					contentStyle: { backgroundColor: "black" },
				}}
			/>
			<VideoView player={playerHandle} style={{ flex: 1 }} />
			<Controls
				style={{ position: "absolute", top: 0 }}
				poster={pkg?.poster}
				title={video?.name}
				subtitle={artist?.name} //TODO: Add package name if video is extra
				duration={file?.duration ?? playerHandle.duration}
			/>
		</>
	);
};
