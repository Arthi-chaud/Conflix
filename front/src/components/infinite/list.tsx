import { LegendList } from "@legendapp/list/react-native";
import { type ReactNode, useMemo } from "react";
import { StyleSheet, withUnistyles } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Divider } from "@/primitives/divider";

const LList = withUnistyles(LegendList);

export default function InfiniteList<T extends { id: string }>({
	query,
	render,
}: {
	query: InfiniteQuery<T>;
	render: (item: T | undefined) => ReactNode;
}) {
	const { data, fetchNextPage, hasNextPage } = useInfiniteQuery(query);
	const items = useMemo(() => data?.pages.flat() ?? [], [data]);

	return (
		<LList
			style={styles.root}
			data={items}
			renderItem={({ item }) => render(item as T | undefined)}
			keyExtractor={(item, idx) =>
				item === undefined ? `skeleton-${idx}` : (item as T).id
			}
			ItemSeparatorComponent={() => <Divider h withInsets />}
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
