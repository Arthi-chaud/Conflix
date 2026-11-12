import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Icon, Star } from "@/primitives/icons";

export const Rating = ({
	rating,
}: {
	// Out of 100
	rating: number | undefined;
}) => {
	ratingStyles.useVariants({ skeleton: rating === undefined });
	return (
		<View style={ratingStyles.root}>
			{[0, 0, 0, 0, 0].map((_, idx) => (
				<Icon
					key={idx}
					icon={Star}
					size="small"
					color="primary"
					style={ratingStyles.star(rating ?? 0, idx)}
				/>
			))}
		</View>
	);
};

const ratingStyles = StyleSheet.create((theme) => ({
	root: {
		flexDirection: "row",
		gap: theme.gap(0.25),
		justifyContent: "center",
		variants: {
			skeleton: {
				true: {
					backgroundColor: theme.colors.skeleton,
					borderRadius: theme.borderRadius.button,
				},
				false: {},
			},
		},
	},
	star: (rating: number, starIndex: number) => ({
		variants: {
			skeleton: {
				true: {
					opacity: 0,
				},
				false: {
					opacity: Math.ceil(rating / 20) >= starIndex + 1 ? 1 : 0.5,
				},
			},
		},
	}),
}));
