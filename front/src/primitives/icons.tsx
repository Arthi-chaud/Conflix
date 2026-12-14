import type { IconProps } from "iconsax-react-nativejs";
import * as Iconsax from "iconsax-react-nativejs";
import type { ViewStyle } from "react-native";
import { useUnistyles, withUnistyles } from "react-native-unistyles";

type IconStyle = { color?: string; size?: number } & ViewStyle;

type Props = {
	icon: IconType;
	style?: IconStyle | IconStyle[];
	color?: "primary" | "secondary" | "inverse";
	size?: "small" | "normal" | "large";
	variant?: IconProps["variant"];
};

export const Icon = withUnistyles(
	({ icon: Icon, style, variant, color, size }: Props) => {
		const { theme, rt } = useUnistyles();
		size ??= "normal";
		return (
			<Icon
				key={theme.name}
				style={style as any}
				size={
					size === "small"
						? theme.fontSize.rem(rt, 1)
						: size === "normal"
							? theme.fontSize.rem(rt, 1.5)
							: theme.fontSize.rem(rt, 3)
				}
				color={
					color === "inverse"
						? theme.op.colors.text.primary
						: theme.colors.text[color ?? "primary"]
				}
				variant={variant ?? "Outline"}
			/>
		);
	},
);

export type IconType = React.FunctionComponent<IconProps>;
// https://iconsax-react.pages.dev/
export const Play = Iconsax.Play;
export const Pause = Iconsax.Pause;
//Nav
export const Home = Iconsax.Home2;
export const Artist = Iconsax.Profile;
export const Artists = Iconsax.Profile2User;
export const Movies = Iconsax.VideoHorizontal;
export const Extras = Iconsax.Video;
export const Disc = Iconsax.Cd;
export const Videos = Extras;
export const Settings = Iconsax.Setting2;
export const Grid = Iconsax.Grid2;
export const LargeGrid = Iconsax.RowVertical;
export const List = Iconsax.HamburgerMenu;
export const Filter = Iconsax.Filter;
export const Check = Iconsax.TickCircle;
export const Uncheck = Iconsax.CloseCircle;
export const Asc = Iconsax.ArrowUp3;
export const Desc = Iconsax.ArrowDown3;
export const OpenMenu = Iconsax.ArrowDown3;
export const Star = Iconsax.Star1;
export const Err = Iconsax.CloseCircle;
export const Scan = Iconsax.Scan;
export const Clean = Iconsax.Broom;
export const Back = Iconsax.ArrowLeft2;
