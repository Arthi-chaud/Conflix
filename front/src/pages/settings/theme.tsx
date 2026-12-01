import { useAtom } from "jotai";
import { useTranslation } from "react-i18next";
import { Appearance } from "react-native";
import { Menu, MenuItem } from "@/components/menu";
import { Row } from "@/pages/settings/components";
import { Check, Icon, OpenMenu } from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { colorSchemePreference } from "@/state/color-scheme";
import { languagePreference } from "@/state/lang";
import { Languages } from "@/translations";

export const ThemeSettings = () => {
	const { t } = useTranslation();
	const [colorScheme, setColorScheme] = useAtom(colorSchemePreference);
	const [language, setLanguage] = useAtom(languagePreference);
	return (
		<>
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
		</>
	);
};
