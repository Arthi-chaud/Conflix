import type { ComponentProps, ReactNode } from "react";
import type { Button } from "@/primitives/button";
import type { IconType } from "@/primitives/icons";

export type MenuProps = Omit<
	ComponentProps<typeof Button>,
	"href" | "onPress"
> & {
	children: ReactNode | ReactNode[];
};
export type MenuItemProps = {
	label: string;
	icon?: IconType;
	onPress: () => void;
};
