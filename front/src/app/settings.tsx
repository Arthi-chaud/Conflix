import { useTranslation } from "react-i18next";
import { ScrollView } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Section } from "@/pages/settings/components";
import { TaskButtonRow } from "@/pages/settings/tasks";
import { ThemeSettings } from "@/pages/settings/theme";

export default function SettingsPage() {
	const { t } = useTranslation();
	return (
		<ScrollView style={styles.root}>
			<Section title={t("settings.interface.header")}>
				<ThemeSettings />
			</Section>

			<Section title={t("settings.files.header")}>
				<TaskButtonRow />
			</Section>
		</ScrollView>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: { padding: theme.gap(1) },
}));
