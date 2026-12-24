import { useRouter } from "expo-router";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { processColor, View } from "react-native";
import { GradientMaskView } from "react-native-gradient-mask";
import {
	StyleSheet,
	type UnistylesBreakpoints,
	withUnistyles,
} from "react-native-unistyles";
import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { Button } from "@/primitives/button";
import { Play } from "@/primitives/icons";
import { Text } from "@/primitives/text";
import { Breakpoints } from "@/theme";
import { formatMovieDuration } from "@/utils/duration";
import { mkPlayerPath } from "@/utils/player-path";
import { Rating } from "./rating";

export const Header = ({
	package: p,
	stats,
}: {
	package:
		| PackageWithRelations<"artist" | "poster" | "metadata" | "backdrop">
		| undefined;
	stats: {
		duration: number | undefined | null;
		moviesCount: number | undefined;
		firstMovieId: string | null | undefined;
	};
}) => {
	const { t } = useTranslation();
	const router = useRouter();
	styles.useVariants({ hasBackdrop: p === undefined || !!p?.backdrop });
	return (
		<View style={styles.root}>
			{(p === undefined || p?.backdrop) && (
				<View style={styles.backdropContainer}>
					<GradientMask>
						<Image
							borderRadius={false}
							image={p?.backdrop}
							containerRatio="thumbnail"
							quality="original"
						/>
					</GradientMask>
				</View>
			)}
			<View style={styles.container}>
				<View style={styles.posterContainer}>
					<Image image={p?.poster} containerRatio="poster" quality="original" />
				</View>
				<View style={styles.textContainer}>
					<Text content={p?.name} variant="title" style={styles.text} />
					<Text
						content={p?.artist.name}
						variant="secondaryTitle"
						style={styles.text}
					/>
					{(p?.metadata.rating !== null ||
						!!p?.releaseDate ||
						stats.duration !== null) && (
						<View style={styles.stats}>
							{[
								p?.releaseDate !== null && (
									<Text content={p?.releaseDate?.getFullYear()?.toString()} />
								),
								stats.duration !== null && (
									<Text
										content={
											stats.duration === undefined
												? undefined
												: formatMovieDuration(stats.duration)
										}
									/>
								),
								p?.metadata.rating !== null && (
									<Rating rating={p?.metadata.rating} />
								),
							]
								.filter((s) => !!s)
								.reduce((rest, curr) => (
									<>
										{rest}
										<Text content="•" />
										{curr}
									</>
								)) || null}
						</View>
					)}
					{(stats.moviesCount === undefined || stats.moviesCount >= 1) && (
						<Button
							icon={Play}
							title={t("actions.play")}
							onPress={() => {
								stats.firstMovieId
									? router.navigate(mkPlayerPath("movie", stats.firstMovieId))
									: undefined;
							}}
							disabled={stats.moviesCount === undefined}
						/>
					)}
				</View>
			</View>
		</View>
	);
};

const UGradientMask = withUnistyles(GradientMaskView);
const VerticalGradientMask = withUnistyles(GradientMaskView, (_, rt) => ({
	locations: rt.screen.width >= Breakpoints.md ? [0, 0.1] : [0, 0],
}));
const GradientMask = ({ children }: { children: ReactNode }) => {
	const colors = [
		processColor("rgba(0,0,0,0)")!,
		processColor("rgba(0,0,0,1)")!,
	] as any;
	return (
		<VerticalGradientMask
			colors={colors}
			direction="right"
			style={styles.gradientMask}
		>
			<VerticalGradientMask
				colors={colors}
				direction="left"
				style={styles.gradientMask}
			>
				<UGradientMask
					colors={colors}
					locations={[0, 0.45]}
					direction="bottom"
					style={styles.gradientMask}
				>
					{children}
				</UGradientMask>
			</VerticalGradientMask>
		</VerticalGradientMask>
	);
};

const LargeViewBreakpoint: keyof UnistylesBreakpoints = "md";

const styles = StyleSheet.create((theme, rt) => ({
	root: { width: "100%", alignItems: "center" },
	backdropContainer: {
		width: "100%",
		maxWidth: Breakpoints.md,
		aspectRatio: 16 / 9,
	},
	container: {
		maxWidth: Breakpoints.lg,
		width: "100%",
		gap: theme.gap(3),
		flexDirection: { xs: "column", [LargeViewBreakpoint]: "row" },
		maxHeight: { md: rt.screen.height / 2 },
		variants: {
			hasBackdrop: {
				true: {
					top: { xs: "-15%", [LargeViewBreakpoint]: "-10%" },
					marginBottom: { xs: "-15%", [LargeViewBreakpoint]: "0%" },
				},
				false: { paddingVertical: theme.gap(4) },
			},
		},
	},
	posterContainer: {
		aspectRatio: { xs: 1.5, sm: 1.75, [LargeViewBreakpoint]: 1 },
		flex: { xs: undefined, [LargeViewBreakpoint]: 1 },
	},
	textContainer: {
		flex: { xs: undefined, [LargeViewBreakpoint]: 1, lg: 1 },
		alignItems: { xs: "center", [LargeViewBreakpoint]: "flex-start" },
		justifyContent: "center",
		gap: { xs: theme.gap(2), [LargeViewBreakpoint]: theme.gap(5) },
	},
	text: { textAlign: "center" },
	gradientMask: { flex: 1 },
	stats: { flexDirection: "row", alignItems: "center", gap: theme.gap(0.75) },
}));
