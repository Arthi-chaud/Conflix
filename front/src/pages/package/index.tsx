import { useLocalSearchParams } from "expo-router";
import { ScrollView } from "react-native";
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
		<ScrollView style={styles.root}>
			<Header package={packageData} />
		</ScrollView>
	);
}

const styles = StyleSheet.create(() => ({
	root: { flex: 1 },
}));
