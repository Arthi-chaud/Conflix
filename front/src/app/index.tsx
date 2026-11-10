import { useRouter } from "expo-router";
import { useEffect } from "react";

export default function TabLayout() {
	const router = useRouter();

	useEffect(() => {
		router.replace("/packages/index");
	}, []);

	return null;
}
