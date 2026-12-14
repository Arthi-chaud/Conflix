import * as RadixSlider from "@radix-ui/react-slider";
import { View } from "react-native";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import type { Props } from "./props";

const SliderRoot = withUnistyles(RadixSlider.Root);
const SliderTrack = withUnistyles(RadixSlider.Track);
const SliderRange = withUnistyles(RadixSlider.Range);
const SliderThumb = withUnistyles(RadixSlider.Thumb);

export const Slider = (props: Props) => {
	return (
		<SliderRoot
			disabled={props.disabled}
			value={[props.value]}
			style={styles.root}
			min={0}
			max={props.maxValue}
			step={5}
			onValueChange={(v) => {
				if (v.length !== 0) {
					props.onChange(v[0]);
				}
			}}
		>
			<SliderTrack style={styles.track}>
				<SliderRange style={styles.range} />

				{!!props.maxValue && (
					<View style={styles.marks}>
						{props.marks.map((m) =>
							m ? (
								<View
									key={m - props.value}
									style={[
										styles.mark,
										{ left: `${(100 * m) / props.maxValue}%` },
										props.value > m ? { backgroundColor: "black" } : null,
									]}
								/>
							) : null,
						)}
					</View>
				)}
			</SliderTrack>
			<SliderThumb />
		</SliderRoot>
	);
};
const styles = StyleSheet.create((theme) => ({
	root: {
		position: "relative",
		display: "flex",
		flexDirection: "row",
		alignItems: "center",
		width: "100%",
		userSelect: "none",
		touchAction: "none",
	},
	track: {
		position: "relative",
		width: "100%",
		borderRadius: theme.borderRadius.button,
		backgroundColor: theme.colors.divider,
		overflow: "hidden",
		height: theme.gap(1.25),
	},
	range: {
		position: "absolute",
		backgroundColor: theme.colors.text.primary,
		height: "100%",
	},
	marks: {
		position: "relative",
		width: "100%",
		height: "100%",
		flexDirection: "row",
		justifyContent: "flex-start",
		alignItems: "center",
		userSelect: "none",
		touchAction: "none",
		zIndex: 1,
		overflow: "hidden",
		borderRadius: theme.borderRadius.button,
	},
	mark: {
		width: 2,
		height: "100%",
		backgroundColor: theme.colors.divider,
	},
}));
