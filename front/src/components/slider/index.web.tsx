import * as RadixSlider from "@radix-ui/react-slider";
import * as RadixTooltip from "@radix-ui/react-tooltip";
import { View } from "react-native";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { Text } from "@/primitives/text";
import type { Props } from "./props";

const SliderRoot = withUnistyles(RadixSlider.Root);
const SliderTrack = withUnistyles(RadixSlider.Track);
const SliderRange = withUnistyles(RadixSlider.Range);
const SliderThumb = withUnistyles(RadixSlider.Thumb);

const TooltipRoot = withUnistyles(RadixTooltip.Root);
const TooltipProvider = withUnistyles(RadixTooltip.Provider);
const TooltipTrigger = withUnistyles(RadixTooltip.Trigger);
const TooltipPortal = withUnistyles(RadixTooltip.Portal);
const TooltipContent = withUnistyles(RadixTooltip.Content);
const TooltipArrow = withUnistyles(RadixTooltip.Arrow);

export const Slider = (props: Props) => {
	return (
		<TooltipProvider skipDelayDuration={0} delayDuration={0}>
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
							{props.marks.map(([s, m], i) => (
								<TooltipRoot key={m}>
									<TooltipTrigger
										style={{
											all: "unset",
											height: "100%",
											width:
												i < props.marks.length - 1
													? `${(100 * (props.marks[i + 1][1] - m)) / props.maxValue}%`
													: "auto",
											flex: i === props.marks.length - 1 ? 1 : undefined,
										}}
									>
										<View
											style={[
												styles.mark,
												props.value >= m && {
													borderColor: "black",
												},
												Math.ceil(m) === 0 && {
													borderColor: "transparent",
												},
											]}
										/>
									</TooltipTrigger>
									<TooltipPortal>
										<TooltipContent sideOffset={8}>
											<View style={styles.tooltipContainer}>
												<Text content={s} />
											</View>
											<TooltipArrow style={styles.tooltipArrow} />
										</TooltipContent>
									</TooltipPortal>
								</TooltipRoot>
							))}
						</View>
					)}
				</SliderTrack>
				<SliderThumb />
			</SliderRoot>
		</TooltipProvider>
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
		width: "100%",
		height: "100%",
		borderLeftWidth: 2,
		borderColor: theme.colors.divider,
	},
	tooltipContainer: {
		backgroundColor: theme.colors.background,
		borderRadius: theme.borderRadius.tile,
		overflow: "hidden",
		padding: theme.gap(1),
	},
	tooltipArrow: {
		fill: theme.colors.background,
	} as any,
}));
