import { useRouter } from "expo-router";
import { View } from "react-native";
import { getPackages } from "@/api/queries";
import { useInfiniteQuery } from "@/api/query";
import { PackageSortingKey } from "@/models/package";
import { SortOrder } from "@/models/sort";
import { Button } from "@/primitives/button";
import { Icon, Play } from "@/primitives/icons";
import { Text } from "@/primitives/text";
import { colorSchemePreference } from "@/state/color-scheme";
import { store } from "@/state/store";

export default function TabLayout() {
	const packages = useInfiniteQuery(
		getPackages({
			sort: PackageSortingKey.Name,
			order: SortOrder.Asc,
			filters: {},
			include: [],
		}),
	);
	const router = useRouter();
	// useEffect(() => {
	// 	const firstItem = packages.data?.pages.at(0)?.at(0);
	// 	if (firstItem) {
	// 		router.push(`/packages/${firstItem.id}`);
	// 	}
	// }, [packages]);
	return (
		<View style={{ alignItems: "flex-start" }}>
			<Button
				title="Switch color theme"
				onPress={() => {
					console.log("switcing theme");
					store.set(
						colorSchemePreference,
						store.get(colorSchemePreference) === "light" ? "dark" : "light",
					);
				}}
			></Button>
			<Icon icon={Play} color="primary" />
			<Text content="I am text" variant="title" />
			<Text content="I am text" variant="secondaryTitle" />
			<Text content="I am text" variant="thirdTitle" />
			<Text content="I am text" variant="buttonLabel" />
			<Text content="I am text" variant="itemLabel" />
			<Text content="I am text" variant="itemText" />
			<Button icon={Play} title="AA" variant="text" onPress={() => {}} />
			<Button
				icon={Play}
				title="AA"
				variant="text"
				size="small"
				onPress={() => {}}
			/>
			<Button icon={Play} title="AA" variant="filled" onPress={() => {}} />

			<Button
				icon={Play}
				title="AA"
				variant="filled"
				size="small"
				onPress={() => {}}
			/>
			<Button icon={Play} variant="filled" onPress={() => {}} />
			<Button icon={Play} variant="text" onPress={() => {}} />

			<Button title="AA" variant="text" onPress={() => {}} />
			<Button title="AA" variant="filled" onPress={() => {}} />
		</View>
	);
}
