import type { Href } from "expo-router";
import type { ReactNode } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Divider } from "@/primitives/divider";
import {
	Artists,
	Icon,
	type IconType,
	Movies,
	Settings,
	Videos,
} from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";

export const Navigation = ({ children }: { children: ReactNode }) => {
	return (
		<View style={{ flex: 1 }}>
			<NavigationBar />
			{children}
		</View>
	);
};

const NavigationBar = () => {
	return (
		<View style={styles.root}>
			<View style={styles.content}>
				<View style={[styles.group, styles.leading]}>
					<Pressable style={styles.icon}>
						<Text variant="secondaryTitle" content="Conflix" />
					</Pressable>
					<NavigationItem icon={Artists} label="Artists" href="/artists" />
					<Divider v />
					<NavigationItem icon={Movies} label="Movies" href="/packages" />
					<Divider v />
					<NavigationItem icon={Videos} label="Extras" href="/extras" />
				</View>

				<View style={[styles.group, styles.trailing]}>
					<Pressable href={"/settings"}>
						<Icon icon={Settings} />
					</Pressable>
				</View>
			</View>
			<Divider h withInsets />
		</View>
	);
};

const NavigationItem = ({
	icon,
	label,
	href,
}: {
	icon: IconType;
	label: string;
	href: Href;
}) => {
	return (
		<Pressable style={styles.itemContainer} href={href}>
			<Icon icon={icon} />
			<Text content={label} variant="itemLabel" />
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		backgroundColor: theme.colors.background,
	},
	content: {
		padding: theme.gap(2),
		flexDirection: "row",
		justifyContent: "space-between",
	},
	icon: { paddingRight: theme.gap(4) },
	group: {
		gap: theme.gap(1),
		flexDirection: "row",
		alignItems: "center",
	},
	itemContainer: {
		flexDirection: "row",
		gap: theme.gap(1),
		alignItems: "center",
	},
	leading: {},
	trailing: {},
}));
