import type { IconProps } from "iconsax-react-nativejs";
import * as Iconsax from "iconsax-react-nativejs";
import { useUnistyles } from "react-native-unistyles";

type IconStyle = { color?: string; size?: number };

type Props = {
	icon: IconType;
	style?: IconStyle | IconStyle[];
	variant?: IconProps["variant"];
};

export const Icon = ({ icon: Icon, style, variant }: Props) => {
	const { theme } = useUnistyles();
	const size = Array.isArray(style)
		? style.find(({ size }) => size)?.size
		: style?.size;
	const color = Array.isArray(style)
		? style.find(({ color }) => color)?.color
		: style?.color;
	return (
		<Icon
			key={theme.name}
			style={style as any}
			size={size}
			color={color ?? theme.colors.text.primary}
			variant={variant ?? "Outline"}
		/>
	);
};

export type IconType = React.FunctionComponent<IconProps>;
// https://iconsax-react.pages.dev/
export const Play = Iconsax.Play;
