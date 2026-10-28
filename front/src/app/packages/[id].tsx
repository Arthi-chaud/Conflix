import { useLocalSearchParams } from "expo-router";
import { View } from "react-native";
import { getPackage } from "@/api/queries";
import { useQuery } from "@/api/query";
import { Image } from "@/components/image";
import { Text } from "@/primitives/text";

export default function PackagePage() {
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
		<View style={{ flex: 1 }}>
			{packageData && (
				<>
					<Text variant="itemText" color="primary">
						{`${packageData.name} by ${packageData.artist.name} (has poster: ${packageData.poster !== null}). Desc: ${packageData.metadata.description}`}
					</Text>
					<Image
						image={packageData.poster}
						quality="original"
						containerRatio="poster"
						style={{ width: "100%" }}
					/>

					{/*<Image
						image={packageData.banner}
						quality="original"
						containerRatio="thumbnail"
						style={{ width: "100%" }}
					/>

					<Image
						image={packageData.backdrop}
						quality="original"
						containerRatio="thumbnail"
						style={{ width: "100%" }}
					/>*/}
				</>
			)}
		</View>
	);
}
