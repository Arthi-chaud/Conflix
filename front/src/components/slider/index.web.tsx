import * as RadixSlider from "@radix-ui/react-slider";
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
			max={100}
			onValueChange={(v) => {
				if (v.length !== 0) {
					props.onChange(v[0]);
				}
			}}
		>
			<SliderTrack style={styles.track}>
				<SliderRange style={styles.range} />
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
		borderRadius: theme.borderRadius.button,
		overflow: "hidden",
		height: "100%",
	},
}));
