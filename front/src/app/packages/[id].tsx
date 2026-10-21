import { useLocalSearchParams } from "expo-router";
import { View } from "react-native";
import { getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";
import { Text } from "@/primitives/text";
export default function PackagePage() {
	const { id: packageId } = useLocalSearchParams<{ id: string }>();
	const { data: packageData } = useQuery(
		getPackage(packageId, ["artist", "poster", "metadata"]),
	);
	return (
		<View>
			{packageData && (
				<Text variant="itemText" color="primary">
					{`${packageData.name} by ${packageData.artist.name} (has poster: ${packageData.poster !== null}). Desc: ${packageData.metadata.description}`}
				</Text>
			)}
		</View>
	);
}
