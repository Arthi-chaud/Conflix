import { type Href, usePathname } from "expo-router";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Divider } from "@/primitives/divider";
import {
	Artists,
	Disc,
	Icon,
	type IconType,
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
	const { t } = useTranslation();
	return (
		<View style={styles.root}>
			<View style={styles.content}>
				<View style={[styles.group, styles.leading]}>
					<Pressable style={styles.icon} href="/">
						<Text variant="secondaryTitle" content="Conflix" />
					</Pressable>
					<Divider v />
					<NavigationItem
						icon={Artists}
						label={t("models.artist_plural")}
						href="/artists"
					/>
					<Divider v />
					<NavigationItem
						icon={Disc}
						label={t("models.packages_plural")}
						href="/packages"
					/>
					<Divider v />
					<NavigationItem
						icon={Videos}
						label={t("models.movie_plural")}
						href="/extras"
					/>
				</View>

				<View style={[styles.group, styles.trailing]}>
					<Pressable href={"/" /*TODO:*/}>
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
	const p = usePathname();
	const isSelected = p === href;
	return (
		<Pressable style={styles.itemContainer} href={href}>
			<Icon icon={icon} variant={isSelected ? "Bold" : undefined} />
			<Text
				content={label}
				variant="itemLabel"
				style={[
					{ fontWeight: isSelected ? "bold" : undefined },
					styles.navItemText,
				]}
			/>
		</Pressable>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		backgroundColor: theme.colors.background,
	},
	content: {
		paddingVertical: theme.gap(1),
		paddingHorizontal: theme.gap(2),
		flexDirection: "row",
		justifyContent: "space-between",
	},
	icon: {},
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
	navItemText: {
		display: { xs: "none", md: undefined },
	},
}));
