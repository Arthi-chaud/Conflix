import { View } from "react-native";
import type { ViewProps } from "react-native-svg/lib/typescript/fabric/utils";
import { StyleSheet } from "react-native-unistyles";
import type { RequireExactlyOne } from "type-fest";

type DividerProps = {
	withInsets?: true;
	containerProps?: ViewProps;
	boxProps?: ViewProps;
} & RequireExactlyOne<Record<"h" | "v", boolean>>;

export const Divider = ({ withInsets, ...props }: DividerProps) => {
	styles.useVariants({
		variant: withInsets ? "withInsets" : undefined,
		direction: props.v ? "vertical" : "horizontal",
	});
	return (
		<View
			{...props.containerProps}
			style={[styles.root, props.containerProps?.style]}
		>
			<View {...props.boxProps} style={[styles.line, props.boxProps?.style]} />
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		userSelect: "none",
		variants: {
			variant: { withInsets: {}, default: {} },
			direction: {
				horizontal: { width: "100%" },
				vertical: { height: "100%" },
			},
		},
		compoundVariants: [
			{
				direction: "horizontal",
				variant: "withInsets",
				styles: {
					paddingHorizontal: theme.gap(2),
				},
			},

			{
				direction: "vertical",
				variant: "withInsets",
				styles: {
					paddingVertical: theme.gap(2),
				},
			},
		],
	},
	line: {
		backgroundColor: theme.colors.divider,
		variants: {
			variant: { withInsets: {}, default: {} },
			direction: {
				horizontal: {
					width: "100%",
					height: 1,
				},
				vertical: {
					height: "100%",
					width: 1,
				},
			},
		},
	},
}));
