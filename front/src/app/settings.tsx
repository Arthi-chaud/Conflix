import { useAtom } from "jotai";
import type { ReactNode } from "react";
import { useTranslation } from "react-i18next";
import { Appearance, ScrollView, View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Menu, MenuItem } from "@/components/menu";
import { SectionHeader } from "@/components/section-header";
import { Check, Icon, OpenMenu } from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { Text } from "@/primitives/text";
import { colorSchemePreference } from "@/state/color-scheme";
import { languagePreference } from "@/state/lang";
import { type Language, Languages } from "@/translations";

export default function SettingsPage() {
	const { t } = useTranslation();
	const [colorScheme, setColorScheme] = useAtom(colorSchemePreference);
	const [language, setLanguage] = useAtom(languagePreference);
	return (
		<ScrollView style={styles.root}>
			<SectionHeader title={t("settings.interface.header")} />
			<View style={styles.section}>
				<Row
					title={t("settings.interface.useDarkMode")}
					trailing={
						<Pressable
							disabled={colorScheme === "system"}
							onPress={() =>
								setColorScheme(colorScheme === "light" ? "dark" : "light")
							}
						>
							<Icon
								icon={Check}
								variant={
									(colorScheme === "system"
										? (Appearance.getColorScheme() ?? "light")
										: colorScheme) === "dark"
										? "Bold"
										: "Outline"
								}
							/>
						</Pressable>
					}
				/>
				<Row
					title={t("settings.interface.useSystemTheme")}
					trailing={
						<Pressable
							onPress={() =>
								setColorScheme(
									colorScheme === "system"
										? (Appearance.getColorScheme() ?? "light")
										: "system",
								)
							}
						>
							<Icon
								icon={Check}
								variant={colorScheme === "system" ? "Bold" : "Outline"}
							/>
						</Pressable>
					}
				/>
				<Row
					title={t("settings.interface.language")}
					trailing={
						<Menu
							variant="outlined"
							title={t(`settings.interface.languages.${language}`)}
							icon={OpenMenu}
							iconPosition="right"
						>
							{Languages.map((l) => (
								<MenuItem
									key={l}
									label={t(`settings.interface.languages.${l}`, {
										lng: l,
									})}
									icon={l === language ? Check : undefined}
									onPress={() => setLanguage(l)}
								/>
							))}
						</Menu>
					}
				/>
			</View>
		</ScrollView>
	);
}

const Row = ({ title, trailing }: { title: string; trailing: ReactNode }) => {
	return (
		<View style={styles.row}>
			<Text content={title} variant="itemText" />
			{trailing}
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: { padding: theme.gap(1) },
	section: {
		gap: theme.gap(1.5),
		paddingHorizontal: theme.gap(1.5),
		paddingLeft: theme.gap(2),
	},
	row: {
		flexDirection: "row",
		justifyContent: "space-between",
		alignItems: "center",
	},
}));
