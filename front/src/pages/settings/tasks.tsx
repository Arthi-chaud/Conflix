import { useQueryClient } from "@tanstack/react-query";
import { useCallback, useEffect } from "react";
import { useTranslation } from "react-i18next";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getScannerTasks } from "@/api/queries";
import { useQuery } from "@/api/query";
import { Button } from "@/primitives/button";
import { Clean, Scan } from "@/primitives/icons";
import { Text } from "@/primitives/text";
import { showErrorToast, showSuccessToast } from "@/primitives/toast";
import { useApi } from "@/state/api";
import { Row } from "./components";

export const TaskButtonRow = () => {
	const { t } = useTranslation();
	const api = useApi();
	const { data: scannerState } = useQuery(getScannerTasks());
	const client = useQueryClient();
	const requestTask = useCallback(
		async (task: "scan" | "clean") => {
			return (task === "scan" ? api.requestScan() : api.requestClean())
				.then(() => {
					showSuccessToast({ text: t("settings.files.tasks.success") });
					client.invalidateQueries({});
				})
				.catch((e) => {
					showErrorToast({ text: t("settings.files.tasks.failure") });
					// biome-ignore lint/suspicious/noConsole: For debug
					console.error(e);
				});
		},
		[t, client],
	);

	useEffect(() => {
		const qKey = getScannerTasks().key;
		const t = setInterval(
			() => client.invalidateQueries({ queryKey: qKey }),
			3000,
		);
		return () => clearInterval(t);
	}, []);
	return (
		<>
			<Row
				title={t("settings.files.tasks.request")}
				trailing={
					<View style={styles.root}>
						<Button
							variant="filled"
							title={t("settings.files.tasks.scan")}
							icon={Scan}
							onPress={() => requestTask("scan")}
						/>
						<Button
							variant="outlined"
							title={t("settings.files.tasks.clean")}
							icon={Clean}
							onPress={() => requestTask("clean")}
						/>
					</View>
				}
			/>

			{scannerState?.currentTask !== null && (
				<Row
					title={t("settings.files.tasks.current")}
					trailing={
						<View style={styles.root}>
							<Text
								content={scannerState?.currentTask.name}
								variant="itemText"
							/>
						</View>
					}
				/>
			)}

			{scannerState?.pendingTasks.length !== 0 && (
				<Row
					title={t("settings.files.tasks.pending")}
					trailing={
						<Text
							content={
								scannerState
									? scannerState.pendingTasks.length.toString()
									: undefined
							}
							variant="itemText"
						/>
					}
				/>
			)}
		</>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: { flexDirection: "row", alignItems: "center", gap: theme.gap(2) },
	progessBarContainer: {
		width: 56,
		backgroundColor: theme.colors.skeleton,
		borderRadius: theme.borderRadius.tile,
		overflow: "hidden",
	},

	progessBarFill: {
		height: "100%",
		backgroundColor: theme.colors.text.primary,
	},
}));
