import { useRouter } from "expo-router";
import { useEffect } from "react";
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
	const router = useRouter();

	useEffect(() => {
		router.replace("/packages");
	}, []);

	return null;
}
