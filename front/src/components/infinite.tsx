import { LegendList } from "@legendapp/list/react-native";
import { type ReactNode, useMemo } from "react";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Divider } from "@/primitives/divider";

const LList = withUnistyles(LegendList);
const LGrid = withUnistyles(LegendList, (theme, rt) => {
	const breakpoint =
		rt.breakpoint === "portrait"
			? "sm"
			: rt.breakpoint === "landscape"
				? "md"
				: (rt.breakpoint ?? "sm");
	const colCount = theme.layout.grid.columnCount[breakpoint];
	return { numColumns: colCount };
});

export default function InfiniteView<T extends { id: string }>({
	query,
	layout,
	render,
}: {
	query: InfiniteQuery<T>;
	layout: "grid" | "list";
	render: (item: T | undefined) => ReactNode;
}) {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat() ?? [], [data]);
	const Container = layout === "grid" ? LGrid : LList;

	return (
		<Container
			style={styles.root}
			data={items}
			renderItem={({ item }) => render(item as T | undefined)}
			keyExtractor={(item, idx) =>
				item === undefined ? `skeleton-${idx}` : (item as T).id
			}
			ItemSeparatorComponent={
				layout === "list" ? () => <Divider h withInsets /> : undefined
			}
			recycleItems={true}
			onEndReached={() => hasNextPage && fetchNextPage()}
		/>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		padding: theme.gap(1),
	},
}));
