import type {
	UseInfiniteQueryOptions,
	UseQueryOptions,
} from "@tanstack/react-query";
import * as TanStack from "@tanstack/react-query";
import { useMemo } from "react";
import type { Page, PageParams } from "@/models/page";
import { useApi } from "@/state/api";
import { type Api, DefaultPageSize } from "./api";

export type Query<Data> = {
	key: readonly (string | number)[];
	exec: (api: Api, rqContext: TanStack.QueryFunctionContext) => Promise<Data>;
};

export type InfiniteQuery<Data> = {
	key: readonly (string | number)[];
	exec: (
		api: Api,
		rqContext: TanStack.QueryFunctionContext<TanStack.QueryKey, PageParams>,
	) => Promise<Page<Data>>;
};

export type UseQueryArgs<Data> = [
	query: Query<Data>,
	options?: Omit<UseQueryOptions<Data>, "queryKey" | "queryFn">,
];

export type UseInfiniteQueryArgs<Data> = [
	query: InfiniteQuery<Data>,
	options?: Partial<
		Omit<
			UseInfiniteQueryOptions<
				Page<Data>,
				Error,
				TanStack.InfiniteData<Page<Data>, PageParams>,
				TanStack.QueryKey,
				PageParams
			>,
			"queryKey" | "queryFn"
		>
	>,
];

const PendingQueryArgs = [
	{ key: ["disabled"], exec: async () => undefined },
	{ enabled: false },
];

// TODO: do the same for infinite queries (overload?)
export const dependentOn = <T, Data>(
	queryArg: T | undefined | null,
	f: (q: T) => UseQueryArgs<Data>,
): UseQueryArgs<Data> => {
	if (queryArg === undefined || queryArg === null) {
		return PendingQueryArgs as UseQueryArgs<Data>;
	}
	return f(queryArg);
};

export const useQuery = <Data>(...args: UseQueryArgs<Data>) => {
	const api = useApi();
	const query = useMemo(
		() => ({
			queryKey: args[0].key,
			queryFn: (rqcontext: TanStack.QueryFunctionContext) => {
				return args[0].exec(api, rqcontext);
			},

			...args[1],
		}),
		[args, args[0], args[1], api],
	);
	return TanStack.useQuery(query);
};

export const useInfiniteQuery = <Data>(...args: UseInfiniteQueryArgs<Data>) => {
	const api = useApi();
	const query = useMemo(
		() => ({
			queryKey: args[0].key,
			queryFn: (
				rqcontext: TanStack.QueryFunctionContext<TanStack.QueryKey, PageParams>,
			) => {
				return args[0].exec(api, rqcontext);
			},
			initialPageParam: { take: DefaultPageSize, skip: 0 },
			getNextPageParam: (
				lastPage: Page<Data>,
				_pages: Array<Page<Data>>,
				lastPageParam: PageParams,
				_pagesParams: Array<PageParams>,
			): PageParams | null => {
				if (lastPage.length === 0) {
					return null;
				}
				return {
					take: lastPageParam.take,
					skip: lastPageParam.skip + lastPage.length,
				};
			},
			...args[1],
		}),
		[args, args[0], args[1], api],
	);
	return TanStack.useInfiniteQuery(query);
};
