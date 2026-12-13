import { useAtom } from "jotai";
import type { ComponentProps } from "react";
import { useTranslation } from "react-i18next";
import { Appearance } from "react-native";
import { Menu, MenuItem } from "@/components/menu";
import { Row } from "@/pages/settings/components";
import { Check, Icon, OpenMenu, Uncheck } from "@/primitives/icons";
import { Pressable } from "@/primitives/pressable";
import { colorSchemePreference } from "@/state/color-scheme";
import { languagePreference } from "@/state/lang";
import { Languages } from "@/translations";

const CheckIcon = ({
	checked,
	...props
}: ComponentProps<typeof Icon> & { checked: boolean }) => {
	return (
		<Icon
			icon={checked ? Check : Uncheck}
			variant={checked ? "Bold" : "Outline"}
			{...props}
		/>
	);
};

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
						<CheckIcon
							checked={
								(colorScheme === "system"
									? (Appearance.getColorScheme() ?? "light")
									: colorScheme) === "dark"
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
						<CheckIcon checked={colorScheme === "system"} />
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
