import { View } from "react-native";
import { StyleSheet, type UnistylesBreakpoints } from "react-native-unistyles";
import { Image } from "@/components/image";
import type { PackageWithRelations } from "@/models/package";
import { Text } from "@/primitives/text";
import { Breakpoints } from "@/theme";

export const Header = ({
	package: p,
}: {
	package: PackageWithRelations<"artist" | "poster" | "metadata"> | undefined;
}) => {
	return (
		<View style={styles.root}>
			<View style={styles.container}>
				<View style={styles.posterContainer}>
					<Image image={p?.poster} containerRatio="poster" quality="original" />
				</View>
				<View style={styles.textContainer}>
					<Text content={p?.name} variant="title" />

					<Text content={p?.artist.name} variant="secondaryTitle" />
				</View>
			</View>
		</View>
	);
};

const LargeViewBreakpoint: keyof UnistylesBreakpoints = "md";

const styles = StyleSheet.create((theme, rt) => ({
	root: { width: "100%", alignItems: "center" },
	container: {
		maxWidth: Breakpoints.lg,
		width: "100%",
		gap: theme.gap(3),
		flexDirection: { xs: "column", [LargeViewBreakpoint]: "row" },
		maxHeight: { md: rt.screen.height / 2 },
	},
	posterContainer: {
		aspectRatio: { xs: 1.5, sm: 2, [LargeViewBreakpoint]: 1 },
		flex: { xs: undefined, [LargeViewBreakpoint]: 1 },
	},
	textContainer: {
		flex: { xs: undefined, [LargeViewBreakpoint]: 1, lg: 1 },
		alignItems: { xs: "center", [LargeViewBreakpoint]: "flex-start" },
		justifyContent: "center",
		gap: { xs: theme.gap(2), [LargeViewBreakpoint]: theme.gap(5) },
	},
}));
