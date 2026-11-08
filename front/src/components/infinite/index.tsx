import { LegendList } from "@legendapp/list/react-native";
import { type ComponentProps, type ReactNode, useMemo } from "react";
import {
	StyleSheet,
	type UnistylesBreakpoints,
	withUnistyles,
} from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Divider } from "@/primitives/divider";
import { ControlsComponent, type Layout } from "./controls";

const resolveBreakpoint = (
	breakpoint: keyof UnistylesBreakpoints | undefined,
) => {
	return breakpoint === "portrait"
		? "sm"
		: breakpoint === "landscape"
			? "md"
			: (breakpoint ?? "sm");
};

const LList = withUnistyles(LegendList);
const LGrid = withUnistyles(LegendList, (theme, rt) => {
	const colCount =
		theme.layout.grid.columnCount[resolveBreakpoint(rt.breakpoint)];
	return { numColumns: colCount };
});

const LLargeGrid = withUnistyles(LegendList, (theme, rt) => {
	const colCount =
		theme.layout.largeGrid.columnCount[resolveBreakpoint(rt.breakpoint)];
	return { numColumns: colCount };
});

export default function InfiniteView<T extends { id: string }>({
	query,
	layout,
	render,
	controls,
}: {
	query: InfiniteQuery<T>;
	layout: Layout;
	render: (item: T | undefined) => ReactNode;
	controls?: ComponentProps<typeof ControlsComponent>;
}) {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat() ?? [], [data]);
	const Container =
		layout === "grid" ? LGrid : layout === "large-grid" ? LLargeGrid : LList;

	return (
		<Container
			style={styles.root}
			data={items}
			ListHeaderComponent={
				controls && (() => <ControlsComponent {...controls} />)
			}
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
