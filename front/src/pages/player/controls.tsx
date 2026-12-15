import { useRouter } from "expo-router";
import { useAtom, useAtomValue } from "jotai";
import { useCallback, useEffect, useRef, useState } from "react";
import { View, type ViewStyle } from "react-native";
import { ScopedTheme, StyleSheet } from "react-native-unistyles";
import { Image } from "@/components/image";
import { Slider } from "@/components/slider";
import type { Image as ImageModel } from "@/models/image";
import { Back, Icon, Pause, Play } from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";
import { DarkTheme } from "@/theme";
import { formatProgress, NullProgress } from "@/utils/duration";
import { isPlayingAtom, progressAtom, requestedProgressAtom } from "./state";

const SurfaceColor = `${DarkTheme.colors.background}55`;

type Metadata = {
	poster: ImageModel | null | undefined;
	chapterMarks: [string, number][];
	title: string | undefined;
	subtitle: string | undefined;
	duration: number | null | undefined;
};

export const Controls = ({
	style,
	...metadata
}: { style: ViewStyle } & Metadata) => {
	const [hidden, setHide] = useState(false);
	const timerRef = useRef<number | null>(null);
	const onMove = useCallback(() => {
		if (timerRef.current !== null) {
			clearTimeout(timerRef.current);
		}
		setHide(false);
		timerRef.current = setTimeout(() => setHide(true), 5000);
	}, [setHide]);

	const onToggle = useCallback(() => {
		if (!hidden) {
			setHide(true);
		} else {
			onMove();
		}
	}, [setHide, onMove]);
	useEffect(() => {
		return () => {
			if (timerRef.current !== null) {
				clearTimeout(timerRef.current);
			}
		};
	}, []);
	return (
		<ScopedTheme name="dark">
			<View
				style={[style, styles.root, { opacity: hidden ? 0 : 1 }]}
				onPointerMove={onMove}
				onMouseEnter={onMove}
				onTouchStart={onToggle}
				onPointerDown={onToggle}
				onClick={onToggle} // TODO: Prevent click from toggle play/pause
			>
				<HeaderBar />
				<MediaControls />
				<Bottom {...metadata} />
			</View>
		</ScopedTheme>
	);
};

const styles = StyleSheet.create(() => ({
	root: {
		width: "100%",
		height: "100%",
		justifyContent: "space-between",
	},
}));

const HeaderBar = () => {
	const r = useRouter();
	return (
		<View style={headerStyles.root}>
			<Pressable onPress={() => (r.canGoBack() ? r.back() : r.replace("/"))}>
				<Icon icon={Back} color="primary" />
			</Pressable>
		</View>
	);
};

const headerStyles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		padding: theme.gap(2),
		flexDirection: "row",
		backgroundColor: SurfaceColor,
	},
}));

const MediaControls = () => {
	const [isPlaying, setIsPlaying] = useAtom(isPlayingAtom);
	return (
		<View style={mediaControlStyles.root}>
			<Pressable
				style={mediaControlStyles.button}
				onPress={
					isPlaying ? () => setIsPlaying(false) : () => setIsPlaying(true)
				}
			>
				<Icon icon={isPlaying ? Pause : Play} size="large" />
			</Pressable>
		</View>
	);
};

const mediaControlStyles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		flexDirection: "row",
		justifyContent: "center",
	},
	button: {
		backgroundColor: SurfaceColor,
		borderRadius: theme.borderRadius.tile,
		overflow: "hidden",
	},
}));

const Bottom = (metadata: Metadata) => {
	const progress = useAtomValue(progressAtom);
	const [requestedProgress, requestProgress] = useAtom(requestedProgressAtom);
	return (
		<View style={bottomStyles.root}>
			<View style={bottomStyles.poster}>
				<Image
					image={metadata.poster}
					quality="original"
					containerRatio="poster"
				/>
			</View>
			<View style={bottomStyles.textAndSlider}>
				<Text content={metadata.title} variant="secondaryTitle" />
				<Text content={metadata.subtitle} variant="thirdTitle" />
				<View style={bottomStyles.sliderAndTimes}>
					<Slider
						value={requestedProgress ?? progress ?? 0}
						maxValue={metadata.duration ?? 1}
						marks={metadata.chapterMarks}
						onChange={(newProgress) => {
							if (metadata.duration) {
								requestProgress(newProgress);
							}
						}}
					/>
					<View style={bottomStyles.times}>
						<Text
							content={
								progress === null ? NullProgress : formatProgress(progress)
							}
						/>
						{metadata.duration === null ? (
							<View />
						) : (
							<Text
								content={
									metadata.duration === undefined
										? NullProgress
										: formatProgress(metadata.duration)
								}
							/>
						)}
					</View>
				</View>
			</View>
		</View>
	);
};

const bottomStyles = StyleSheet.create((theme) => ({
	root: {
		width: "100%",
		height: "20%",
		maxHeight: 200,
		flexDirection: "row",
		alignItems: "center",
		backgroundColor: SurfaceColor,
		paddingTop: theme.gap(2),
		paddingBottom: theme.gap(2),
		paddingRight: theme.gap(2),
		gap: theme.gap(1),
	},
	poster: {
		height: "100%",
		aspectRatio: 1,
	},
	sliderAndTimes: {
		width: "100%",
		gap: theme.gap(1),
		flexDirection: "column",
	},
	times: {
		width: "100%",
		flexDirection: "row",
		justifyContent: "space-between",
		alignItems: "center",
	},
	textAndSlider: { flex: 1, justifyContent: "space-evenly", gap: theme.gap(2) },
}));
