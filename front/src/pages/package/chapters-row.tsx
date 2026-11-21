import { LegendList } from "@legendapp/list/react-native";
import { useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { ChapterTile } from "@/components/item/resource/chapter";
import type { ChapterWithRelations } from "@/models/chapter";
import { Breakpoints } from "@/theme";

export const ChaptersRow = ({
	query,
}: {
	query: InfiniteQuery<ChapterWithRelations<"thumbnail">>;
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
			renderItem={({ item: c }) => (
				<View style={styles.item}>
					<ChapterTile chapter={c} />
				</View>
			)}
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
