import { LegendList } from "@legendapp/list/react-native";
import { type ReactNode, useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Breakpoints } from "@/theme";

export const InfiniteRow = <T extends { id: string }>({
	query,
	render,
}: {
	query: InfiniteQuery<T>;
	render: (item: T | undefined) => ReactNode;
}) => {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat() ?? [], [data]);
	return (
		<LegendList
			style={{ height: "auto" }}
			data={items}
			onEndReached={() => hasNextPage && fetchNextPage()}
			horizontal
			numColumns={1}
			recycleItems
			keyExtractor={(c) => c.id}
			renderItem={({ item }) => <View style={styles.item}>{render(item)}</View>}
		/>
	);
};

const styles = StyleSheet.create(() => ({
	item: {
		width: {
			xs: Breakpoints.sm / 3,
			sm: Breakpoints.sm / 3,
			md: Breakpoints.md / 4,
			lg: Breakpoints.lg / 5,
		},
	},
}));
