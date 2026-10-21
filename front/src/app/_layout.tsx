import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useFonts } from "expo-font";
import { DefaultTheme, Stack, ThemeProvider } from "expo-router";
import * as SplashScreen from "expo-splash-screen";
import { Provider } from "jotai";
import { useEffect, useState } from "react";
import { Api } from "@/api/api";
import { apiAtom } from "@/state/api";
import { store as store_ } from "@/state/store";

SplashScreen.preventAutoHideAsync();

export default function RootLayout() {
	const [store] = useState(() => {
		store_.set(apiAtom, new Api(""));
		return store_;
	});
	//TODO: Set query opts
	const [queryClient] = useState(() => new QueryClient());
	const [loaded, error] = useFonts({
		Manrope: require("@/assets/fonts/Manrope.ttf"),
	});

	useEffect(() => {
		if (loaded || error) {
			SplashScreen.hideAsync();
		}
	}, [loaded, error]);

	if (!loaded && !error) {
		return null;
	}

	return (
		<Provider store={store}>
			<QueryClientProvider client={queryClient}>
				<ThemeProvider value={DefaultTheme}>
					<Stack
						screenOptions={{
							headerTitleStyle: { fontFamily: "Manrope", fontWeight: 500 },
						}}
					/>
				</ThemeProvider>
			</QueryClientProvider>
		</Provider>
	);
}
