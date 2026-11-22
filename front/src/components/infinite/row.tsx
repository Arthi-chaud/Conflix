import { LegendList } from "@legendapp/list/react-native";
import { type ReactElement, type ReactNode, useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Breakpoints } from "@/theme";

export const InfiniteRow = <T extends { id: string }>({
	query,
	render,
	header,
}: {
	header?: ReactElement;
	query: InfiniteQuery<T>;
	render: (item: T | undefined) => ReactNode;
}) => {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat(), [data]);
	return (
		<View style={styles.root}>
			{items !== undefined && items.length > 0 ? header : undefined}
			<LegendList
				data={items ?? []}
				onEndReached={() => hasNextPage && fetchNextPage()}
				horizontal
				style={{ height: "auto" }}
				numColumns={1}
				recycleItems
				keyExtractor={(c) => c.id}
				renderItem={({ item }) => (
					<View style={styles.item}>{render(item)}</View>
				)}
			/>
		</View>
	);
};

const styles = StyleSheet.create(() => ({
	root: { flexDirection: "column" },
	item: {
		width: {
			xs: Breakpoints.sm / 3,
			sm: Breakpoints.sm / 3,
			md: Breakpoints.md / 4,
			lg: Breakpoints.lg / 5,
		},
	},
}));
