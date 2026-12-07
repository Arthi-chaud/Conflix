import type * as yup from "yup";
import {
	type ArtistInclude,
	type ArtistSortingKey,
	type ArtistWithRelations,
	ArtistWithRelationsSchema,
} from "@/models/artist";
import {
	type ChapterInclude,
	type ChapterSortingKey,
	type ChapterWithRelations,
	ChapterWithRelationsSchema,
} from "@/models/chapter";
import {
	type ExtraInclude,
	type ExtraSortingKey,
	type ExtraType,
	type ExtraWithRelations,
	ExtraWithRelationsSchema,
} from "@/models/extra";
import {
	type MovieInclude,
	type MovieSortingKey,
	type MovieWithRelations,
	MovieWithRelationsSchema,
} from "@/models/movie";
import {
	type PackageInclude,
	type PackageSortingKey,
	type PackageWithRelations,
	PackageWithRelationsSchema,
} from "@/models/package";
import { PageSchema } from "@/models/page";
import type { SortOrder } from "@/models/sort";
import { type ScannerTasks, ScannerTasksSchema } from "@/models/task";
import { Service } from "./api";
import type { InfiniteQuery, Query } from "./query";

type Id = string;

export const getArtist = <I extends ArtistInclude | never = never>(
	artistId: Id,
	include: I[] = [],
): Query<ArtistWithRelations<I>> =>
	mkApiQuery({
		path: `/artists/${artistId}`,
		validator: ArtistWithRelationsSchema(include),
		queryArgs: { includes: include },
	});

export const getArtists = <I extends ArtistInclude | never = never>(options: {
	sort: ArtistSortingKey;
	order: SortOrder;
	include: I[];
}): InfiniteQuery<ArtistWithRelations<I>> =>
	mkApiInfiniteQuery({
		path: `/artists`,
		validator: ArtistWithRelationsSchema(options.include),
		queryArgs: {
			sortKey: options.sort,
			sortOrder: options.order,
			includes: options.include,
			filters: {},
		},
	});

export const getExtra = <I extends ExtraInclude | never = never>(
	extraId: Id,
	includes: I[] = [],
): Query<ExtraWithRelations<I>> =>
	mkApiQuery({
		path: `/extras/${extraId}`,
		queryArgs: { includes },
		validator: ExtraWithRelationsSchema(includes),
	});

export const getExtras = <I extends ExtraInclude | never = never>(options: {
	filters: Partial<{ artist: string; package: string; extra_type: ExtraType }>;
	sort: ExtraSortingKey;
	order: SortOrder;
	include: I[];
}): InfiniteQuery<ExtraWithRelations<I>> =>
	mkApiInfiniteQuery({
		path: `/extras`,
		validator: ExtraWithRelationsSchema(options.include),
		queryArgs: {
			sortKey: options.sort,
			sortOrder: options.order,
			includes: options.include,
			filters: options.filters,
		},
	});

export const getChapters = <I extends ChapterInclude | never = never>(options: {
	filters: Partial<{ movie: string }>;
	sort: ChapterSortingKey;
	order: SortOrder;
	include: I[];
}): InfiniteQuery<ChapterWithRelations<I>> =>
	mkApiInfiniteQuery({
		path: `/chapters`,
		validator: ChapterWithRelationsSchema(options.include),
		queryArgs: {
			sortKey: options.sort,
			sortOrder: options.order,
			includes: options.include,
			filters: options.filters,
		},
	});

export const getPackage = <I extends PackageInclude | never = never>(
	packageId: Id,
	includes: I[] = [],
): Query<PackageWithRelations<I>> =>
	mkApiQuery({
		path: `/packages/${packageId}`,
		queryArgs: { includes },
		validator: PackageWithRelationsSchema(includes),
	});

export const getPackages = <I extends PackageInclude | never = never>(options: {
	filters: Partial<{ artist: Id }>;
	sort: PackageSortingKey;
	order: SortOrder;
	include: I[];
}): InfiniteQuery<PackageWithRelations<I>> =>
	mkApiInfiniteQuery({
		path: `/packages`,
		validator: PackageWithRelationsSchema(options.include),
		queryArgs: {
			sortKey: options.sort,
			sortOrder: options.order,
			filters: options.filters,
			includes: options.include,
		},
	});

export const getMovie = <I extends MovieInclude | never = never>(
	movieId: Id,
	includes: I[] = [],
): Query<MovieWithRelations<I>> =>
	mkApiQuery({
		path: `/movies/${movieId}`,
		queryArgs: { includes },
		validator: MovieWithRelationsSchema(includes),
	});

export const getMovies = <I extends MovieInclude | never = never>(options: {
	filters: Partial<{ package: Id; artist: Id }>;
	sort: MovieSortingKey;
	order: SortOrder;
	include: I[];
}): InfiniteQuery<MovieWithRelations<I>> =>
	mkApiInfiniteQuery({
		path: `/movies`,
		validator: MovieWithRelationsSchema(options.include),
		queryArgs: {
			sortKey: options.sort,
			sortOrder: options.order,
			filters: options.filters,
			includes: options.include,
		},
	});

export const getScannerTasks = (): Query<ScannerTasks> =>
	mkApiQuery({
		path: `/tasks`,
		validator: ScannerTasksSchema,
		service: Service.Scanner,
		queryArgs: {},
	});

type MkApiQueryArgs<Data = never> = {
	path: string;
	queryArgs?: {
		query?: Record<string, string | undefined | null>;
		includes?: string[];
	};
	service?: Service;
	validator?: yup.Schema<Data>;
};

export const mkApiQuery = <Data>(arg: MkApiQueryArgs<Data>): Query<Data> => {
	const service = arg.service ?? Service.Api;
	//TODO: sanitise query
	const queryKey = [
		service,
		arg.path,
		arg.queryArgs?.includes
			?.sort((a, b) => a.localeCompare(b))
			.map((s) => `include-${s}`),
		...Object.entries(arg.queryArgs?.query ?? {})
			.filter(([_, value]) => value !== undefined && value !== null)
			.map(([key, value]) => `query-${key}:${value}`),
	].filter((q): q is string => !!q);
	return {
		key: queryKey,
		exec: (api) =>
			api.fetchAndValidate({
				route: arg.path,
				service,
				validator: arg.validator,
				queryParams:
					arg.queryArgs === undefined
						? {}
						: {
								...arg.queryArgs?.query,
								with: arg.queryArgs?.includes?.join(","),
							},
			}),
	};
};

type MkApiInfiniteQueryArgs<Data = unknown> = {
	path: string;
	service?: Service;
	validator: yup.Schema<Data>;
	queryArgs: {
		sortKey: string;
		sortOrder: string;
		includes: string[];
		filters?: Record<string, string | undefined | null>;
	};
};

export const mkApiInfiniteQuery = <Data>(
	arg: MkApiInfiniteQueryArgs<Data>,
): InfiniteQuery<Data> => {
	const service = arg.service ?? Service.Api;
	//TODO: sanitise filters
	const queryKey = [
		service,
		arg.path,
		`sort-${arg.queryArgs.sortKey}`,
		`order-${arg.queryArgs.sortOrder}`,
		arg.queryArgs?.includes
			?.sort((a, b) => a.localeCompare(b))
			.map((s) => `include-${s}`),
		...filtersToQueryKey(arg.queryArgs.filters ?? {}),
	].filter((q): q is string => !!q);
	return {
		key: queryKey,
		exec: (api, context) => {
			const { sortKey, sortOrder, includes, filters } = arg.queryArgs;
			return api.fetchAndValidate({
				route: arg.path,
				service,
				queryParams: {
					sort_by: sortKey,
					order: sortOrder,
					with: includes?.join(","),
					take: context.pageParam?.take.toString(),
					skip: context.pageParam?.skip.toString(),
					...filters,
				},
				validator: PageSchema(arg.validator),
			});
		},
	};
};

const filtersToQueryKey = (
	filters: Record<string, string | null | undefined>,
) => {
	const queryKey: string[] = [];
	Object.entries(filters).forEach(([key, value]) => {
		if (value !== undefined && value !== null) {
			queryKey.push(`filter-${key}-${value}`);
		}
	});
	return queryKey;
};
