import { useLocalSearchParams } from "expo-router";
import { Text, View } from "react-native";
import { getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";

export default function PackagePage() {
	const { id: packageId } = useLocalSearchParams<{ id: string }>();
	const { data: packageData } = useQuery(
		getPackage(packageId, ["artist", "poster", "metadata"]),
	);
	return (
		<View>
			{packageData && (
				<Text>
					{`${packageData.name} by ${packageData.artist.name} (has poster: ${packageData.poster !== null}). Desc: ${packageData.metadata.description}`}
				</Text>
			)}
		</View>
	);
}
