import { LegendList } from "@legendapp/list/react-native";
import {
	type ComponentProps,
	type ReactElement,
	type ReactNode,
	useMemo,
} from "react";
import type { ViewStyle } from "react-native";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Divider } from "@/primitives/divider";
import { resolveBreakpoint } from "@/theme";
import { ControlsComponent, type Layout } from "./controls";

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

export const Infinite = <T extends { id: string }>({
	query,
	layout,
	render,
	header,
	footer,
	style,
}: {
	query: InfiniteQuery<T>;
	layout: Layout;
	render: (item: T | undefined) => ReactNode;
	header?: ReactElement;
	footer?: ReactElement;
	style?: ViewStyle;
}) => {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat() ?? [], [data]);
	const Container =
		layout === "grid" ? LGrid : layout === "large-grid" ? LLargeGrid : LList;

	return (
		<Container
			style={style}
			data={items}
			ListHeaderComponent={header}
			ListFooterComponent={footer}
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
};

export default function InfiniteView<T extends { id: string }>({
	controls,
	...props
}: {
	query: InfiniteQuery<T>;
	layout: Layout;
	render: (item: T | undefined) => ReactNode;
	controls?: ComponentProps<typeof ControlsComponent>;
}) {
	return (
		<Infinite
			{...props}
			style={styles.root}
			header={controls ? <ControlsComponent {...controls} /> : undefined}
		/>
	);
}

const styles = StyleSheet.create((theme) => ({
	root: {
		flex: 1,
		padding: theme.gap(1),
	},
}));
