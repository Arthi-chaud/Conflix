import type { ConfigContext, ExpoConfig } from "expo/config";

const IS_DEV = process.env.APP_VARIANT === "development";

export default (_: ConfigContext): ExpoConfig => ({
	name: IS_DEV ? "Conflix (Dev)" : "Conflix",
	slug: "conflix",
	scheme: "conflix",
	orientation: "portrait",
	userInterfaceStyle: "automatic",
	updates: { enabled: false },
	ios: {
		bundleIdentifier: "com.arthichaud.conflix",
	},
	android: {
		predictiveBackGestureEnabled: false,
		package: "com.arthichaud.conflix",
	},

	web: {
		bundler: "metro",
		output: "single",
	},
	plugins: [
		"expo-router",
		[
			"expo-font",
			{
				fonts: ["./assets/fonts/Manrope.ttf"],
			},
		],
	],
	experiments: {
		typedRoutes: true,
		reactCompiler: true,
	},
	extra: {
		router: {},
		eas: {
			projectId: "b8d8dcdb-a905-4674-9c62-db4256e0d94f",
		},
	},
});
