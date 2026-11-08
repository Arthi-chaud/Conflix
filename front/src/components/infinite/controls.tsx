import { useState } from "react";
import { useTranslation } from "react-i18next";
import { View } from "react-native";
import { StyleSheet } from "react-native-unistyles";
import { Menu, MenuItem } from "@/components/menu";
import { SortOrder } from "@/models/sort";
import { Button } from "@/primitives/button";
import { Asc, Desc, Grid, List } from "@/primitives/icons";

export const useLayoutControl = ({
	default: defaultLayout,
}: {
	default: "grid" | "list";
}) => {
	const [layout, setLayout] = useState(defaultLayout);

	return [
		layout,
		{
			icon: layout === "list" ? Grid : List,
			onUpdate: () => setLayout((l) => (l === "list" ? "grid" : "list")),
		},
	] as const;
};

export type LayoutControl = ReturnType<typeof useLayoutControl>[1];

export const useSortControl = <SortingKey extends string>({
	defaultSort,
	defaultOrder,
	sortingKeys,
	translate,
}: {
	defaultSort: SortingKey;
	defaultOrder: SortOrder;
	sortingKeys: SortingKey[];
	translate: (s: SortingKey) => TranslationKey;
}) => {
	const [{ sort, order }, setSort] = useState({
		sort: defaultSort,
		order: defaultOrder,
	});

	return [
		{ sort, order },
		{
			selected: sort,
			sortingKeys,
			itemLabel: translate,
			icon: order === SortOrder.Asc ? Asc : Desc,
			onOrderUpdate: () =>
				setSort(({ sort, order: o }) => ({
					sort,
					order: o === SortOrder.Asc ? SortOrder.Desc : SortOrder.Asc,
				})),
			onUpdate: (sortingKey: SortingKey) =>
				setSort(({ sort: s, order: o }) => ({
					sort: sortingKey,
					order:
						s === sortingKey
							? o === SortOrder.Asc
								? SortOrder.Desc
								: SortOrder.Asc
							: SortOrder.Asc,
				})),
		},
	] as const;
};
export type SortControl<T extends string> = ReturnType<
	typeof useSortControl<T>
>[1];

export const ControlsComponent = ({
	layout,
	sort,
}: {
	layout?: LayoutControl;
	sort?: SortControl<any>;
}) => {
	const { t } = useTranslation();
	return (
		<View style={styles.root}>
			{sort && (
				<>
					<Menu
						icon={sort.icon}
						title={t(sort.itemLabel(sort.selected))}
						variant="filled"
					>
						{sort.sortingKeys.map((s) => (
							<MenuItem
								key={`${s}-${s === sort.selected}`}
								label={t(sort.itemLabel(s))}
								onPress={() => sort.onUpdate(s)}
								icon={s === sort.selected ? sort.icon : undefined}
							/>
						))}
					</Menu>
				</>
			)}
			{layout && (
				<Button icon={layout.icon} onPress={layout.onUpdate} variant="filled" />
			)}
		</View>
	);
};

const styles = StyleSheet.create((theme) => ({
	root: {
		gap: theme.gap(1),
		paddingHorizontal: theme.gap(1),
		paddingVertical: theme.gap(0.5),
		flexDirection: "row",
		justifyContent: "flex-end",
		width: "100%",
	},
}));
