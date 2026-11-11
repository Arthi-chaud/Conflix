import { Image as ExpoImage } from "expo-image";
import { useEffect, useMemo, useState } from "react";
import { View, type ViewStyle } from "react-native";
import Animated, {
	useAnimatedStyle,
	useSharedValue,
} from "react-native-reanimated";
import { StyleSheet } from "react-native-unistyles";
import type { Image as ImageModel, ImageQuality } from "@/models/image";
import type { IconType } from "@/primitives/icons";
import { Icon } from "@/primitives/icons";
import { useApi } from "@/state/api";
import { Animations } from "@/theme";

type Props = {
	image: ImageModel | undefined | null;
	fallbackIcon?: IconType;
	shadowStyle?: Pick<ViewStyle, "boxShadow">;
	quality: ImageQuality;
	containerRatio: "poster" | "avatar" | "thumbnail";
	borderRadius?: boolean;
	variant?: "fill" | "circle" | "center";
	style?: ViewStyle;
};

export const Image = ({
	image,
	fallbackIcon,
	containerRatio,
	quality,
	variant,
	shadowStyle,
	style,
	borderRadius,
}: Props) => {
	const api = useApi();
	const innerAspectRatio = useMemo(() => {
		switch (containerRatio) {
			case "poster":
				return 2 / 3;
			case "avatar":
				return 1;
			case "thumbnail":
				return 16 / 9;
		}
	}, [containerRatio]);
	styles.useVariants({
		imageType: innerAspectRatio > 1 ? "wide" : "tall",
		shape: variant === "circle" ? "circle" : undefined,
		align: variant === "center" ? "center" : "bottom",
		normalizedThumbnail: variant === "fill",
		hasBorderRadius: borderRadius ?? true,
	});
	const [loadStatus, setLoadStatus] = useState<"done" | "loading" | "error">(
		"loading",
	);
	const fallbackOpacity = useSharedValue(0);

	const fallbackOpacityStyle = useAnimatedStyle(() => ({
		opacity: fallbackOpacity.value,
	}));

	useEffect(() => {
		if (image === null) {
			fallbackOpacity.value = 1;
		} else {
			fallbackOpacity.value = 0;
		}
		setLoadStatus("loading");
	}, [image]);
	return (
		<View style={[styles.outerContainer, style]}>
			<View
				style={[
					{
						aspectRatio: innerAspectRatio,
					},
					styles.innerContainer,
					shadowStyle,
				]}
			>
				{image && loadStatus !== "error" && (
					<Animated.View style={[styles.slot]}>
						<ExpoImage
							style={{ flex: 1 }}
							placeholder={{
								blurhash: image.blurhash ?? undefined,
							}}
							recyclingKey={image.id?.toString()}
							onLoad={() => setLoadStatus("done")}
							contentFit={"cover"}
							placeholderContentFit={"cover"}
							onError={() => {
								setLoadStatus("error");
							}}
							transition={Animations.fades.duration}
							source={{
								uri: api.getImageUrl(image, quality),
							}}
						/>
					</Animated.View>
				)}
				{(!image || loadStatus === "error") && (
					<Animated.View
						style={[
							fallbackOpacityStyle,
							styles.fallbackContainer,
							styles.slot,
						]}
					>
						{fallbackIcon && (
							<Icon icon={fallbackIcon} style={styles.fallbackIcon} />
						)}
					</Animated.View>
				)}
			</View>
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	outerContainer: {
		flex: 1,
		alignItems: "center",
		variants: {
			normalizedThumbnail: {
				true: { aspectRatio: 16 / 9 },
				false: { aspectRatio: 1 },
			},
			align: {
				center: { justifyContent: "center" },
				bottom: {
					justifyContent: "flex-end",
				},
			},
		},
	},
	innerContainer: {
		backgroundColor: theme.colors.skeleton,
		variants: {
			hasBorderRadius: {
				true: {
					borderRadius: theme.borderRadius.tile,
				},
				false: {},
			},
			imageType: {
				tall: { height: "100%", width: undefined },
				wide: { height: undefined, width: "100%" },
			},
			shape: {
				circle: { borderRadius: 99999, overflow: "hidden" },
				default: {},
			},
		},
	},
	slot: {
		width: "100%",
		height: "100%",
		position: "absolute",
		bottom: 0,
		overflow: "hidden",
		variants: {
			hasBorderRadius: {
				true: {
					borderRadius: theme.borderRadius.tile,
				},
				false: {},
			},
		},
	},
	fallbackContainer: {
		flex: 1,
		display: "flex",
		justifyContent: "center",
		alignItems: "center",
	},
	fallbackIcon: {
		color: theme.colors.text.secondary,
	},
}));
