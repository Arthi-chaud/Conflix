import type * as yup from "yup";
import type { Image, ImageQuality } from "@/models/image";

export enum Service {
	Api = "api",
	Scanner = "scanner",
}

export const DefaultPageSize = 20;

type FetchArgs = {
	route: string;
	queryParams: Record<string, string | null | undefined>;
	service: Service;
	data?: Record<string, any>;
	method?: "GET" | "PUT" | "POST" | "DELETE";
};

export class Api {
	getImageUrl(image: Image, q: ImageQuality) {
		return `${this.instanceUrl}/images/${image.id}/${q}`;
	}

	getStreamUrl(filePath: string, method: "direct") {
		return `${this.instanceUrl}/transcoder/video/${btoa(
			String.fromCharCode(...new TextEncoder().encode(filePath)),
		)
			.replaceAll("+", "-")
			.replaceAll("/", "_")
			.replaceAll("=", "")}/direct`;
	}

	async requestScan() {
		return this.fetch({
			route: "/tasks/scan",
			service: Service.Scanner,
			method: "POST",
			queryParams: {},
		});
	}

	async requestClean() {
		return this.fetch({
			route: "/tasks/clean",
			service: Service.Scanner,
			method: "POST",
			queryParams: {},
		});
	}

	// NOTE: On web app, instanceUrl will be the empty string
	// We assume that the app will always be served behind the reverse proxy
	// So /api will hit the Api directly
	// TODO: this means that it will not work if the instance is reverse-proxied as well (e.g. at /conflix)
	constructor(public readonly instanceUrl: string) {}

	async fetchAndValidate<Data = unknown>({
		validator,
		...args
	}: FetchArgs & {
		validator?: yup.Schema<Data>;
	}): Promise<Data> {
		const res = await this.fetch(args);
		if (validator === undefined) {
			return null as Data;
		}
		const json = await res.json();
		return validator.validate(json);
	}

	async fetch({
		route,
		data,
		method,
		service,
		queryParams,
	}: FetchArgs): Promise<Response> {
		const response = await fetch(this.buildURL(route, queryParams, service), {
			method: method ?? "GET",
			body: data ? JSON.stringify(data) : undefined,
			headers: data
				? {
						"Content-Type": "application/json",
					}
				: {},
		});
		if (!response.ok) {
			const json = await response.json();
			const errorMsg = json.error;
			throw new Error(errorMsg);
		}
		return response;
	}

	private getServiceRoute(s: Service): string {
		switch (s) {
			case Service.Api:
				return "api";
			case Service.Scanner:
				return "scanner";
		}
	}

	private buildURL(
		route: string,
		parameters: FetchArgs["queryParams"],
		service: Service,
	): string {
		const queryParams: string[] = [];
		Object.entries(parameters).forEach(([name, value]) => {
			if (value !== undefined && value !== null)
				queryParams.push(`${name}=${value}`);
		});
		const queryString = queryParams.join("&");
		return `${this.instanceUrl}/${this.getServiceRoute(service)}${route}${queryString.length ? `?${queryString}` : ""}`;
	}
}
