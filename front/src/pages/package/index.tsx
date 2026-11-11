import { useLocalSearchParams } from "expo-router";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";
import { Header } from "./header";

export function PackagePage() {
	const { id: packageId } = useLocalSearchParams<{ id: string }>();
	const { data: packageData } = useQuery(
		getPackage(packageId, [
			"artist",
			"poster",
			"metadata",
			"banner",
			"backdrop",
		]),
	);
	return (
		<View style={styles.root}>
			<Header package={packageData} />
		</View>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: { flex: 1, padding: theme.gap(3) },
}));
