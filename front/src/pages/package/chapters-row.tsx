import { LegendList } from "@legendapp/list/react-native";
import { useMemo } from "react";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { type InfiniteQuery, useInfiniteQuery } from "@/api/query";
import { Image } from "@/components/image";
import { Tile } from "@/components/item/tile";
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
					<Tile
						title={c.name}
						subtitle={null}
						imageRatio="thumbnail"
						//TODO:
						onPress={() => {}}
					>
						<Image
							image={c.thumbnail}
							containerRatio="thumbnail"
							quality="original"
						/>
					</Tile>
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
