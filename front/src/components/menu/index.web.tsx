import * as DropdownMenu from "@radix-ui/react-dropdown-menu";
import { useState } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Button } from "@/primitives/button";
import { Asc, Icon } from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";
import type { MenuItemProps, MenuProps } from "./props";

export const Menu = ({ children, ...triggerProps }: MenuProps) => {
	const [isOpen, setOpen] = useState(false);
	return (
		<DropdownMenu.Root open={isOpen} onOpenChange={setOpen}>
			<DropdownMenu.Trigger asChild>
				<Button onPress={() => setOpen(true)} {...triggerProps} />
			</DropdownMenu.Trigger>

			<DropdownMenu.Portal>
				<DropdownMenu.Content>
					<View style={styles.contentRoot}>{children}</View>
				</DropdownMenu.Content>
			</DropdownMenu.Portal>
		</DropdownMenu.Root>
	);
};

// TODO: allow to prevent menu from closing

export const MenuItem = ({ label, icon, onPress }: MenuItemProps) => {
	return (
		<Pressable style={styles.itemRoot} onPress={onPress}>
			{icon ? <Icon icon={icon} /> : <Icon icon={Asc} style={{ opacity: 0 }} />}
			<Text content={label} selectable={false} />
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	contentRoot: {
		overflow: "hidden",
		backgroundColor: theme.colors.background,
		borderRadius: theme.borderRadius.tile,
		borderWidth: theme.borderWidth,
		borderColor: theme.colors.divider,
	},
	itemRoot: {
		gap: theme.gap(1),
		borderRadius: 0,
		flexDirection: "row",
		alignItems: "center",
		padding: theme.gap(1.5),
	},
}));
