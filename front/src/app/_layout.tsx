import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { useFonts } from "expo-font";
import { DefaultTheme, Stack, ThemeProvider } from "expo-router";
import * as SplashScreen from "expo-splash-screen";
import i18next from "i18next";
import { Provider, useAtomValue } from "jotai";
import { useEffect, useMemo, useState } from "react";
import { initReactI18next } from "react-i18next";
import { useColorScheme } from "react-native";
import { Api } from "@/api/api";
import { BackgroundGradient } from "@/components/background-gradient";
import { Navigation } from "@/components/nav";
import { NavigationBar } from "@/components/nav/index.web";
import { ToastManager } from "@/primitives/toast";
import { apiAtom } from "@/state/api";
import { colorSchemePreference } from "@/state/color-scheme";
import { languagePreference } from "@/state/lang";
import { store as store_ } from "@/state/store";
import resources from "@/translations";

SplashScreen.preventAutoHideAsync();
SplashScreen.setOptions({
	duration: 1000,
	fade: true,
});

export default function RootLayout() {
	const [store] = useState(() => {
		store_.set(apiAtom, new Api(""));
		return store_;
	});

	const colorSchemePref = useAtomValue(colorSchemePreference);
	const rnColorScheme = useColorScheme();
	const actualColorScheme = useMemo(() => {
		if (colorSchemePref === "system") {
			return rnColorScheme ?? "light";
		}
		return colorSchemePref;
	}, [rnColorScheme, colorSchemePref]);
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

	useEffect(() => {
		i18next.use(initReactI18next).init({
			interpolation: {
				escapeValue: false,
			},
			returnEmptyString: false,
			fallbackLng: "en",
			lng: store.get(languagePreference),
			resources,
		});
	});

	if (!loaded && !error) {
		return null;
	}

	return (
		<Provider store={store}>
			<QueryClientProvider client={queryClient}>
				<ThemeProvider
					value={{
						...DefaultTheme,
						colors: { ...DefaultTheme.colors, background: "transparent" },
					}}
				>
					<BackgroundGradient />
					<Stack
						screenOptions={{
							statusBarStyle: actualColorScheme === "light" ? "dark" : "light",
							headerShown: true,
							header: () => <NavigationBar />,
							contentStyle: {
								backgroundColor: "transparent",
							},
						}}
					/>
					<ToastManager />
				</ThemeProvider>
			</QueryClientProvider>
		</Provider>
	);
}
