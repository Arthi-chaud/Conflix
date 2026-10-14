import * as yup from "yup";

export const PageSchema = <T>(itemSchema: yup.Schema<T>) =>
	yup.array(itemSchema).required();

export type Page<T> = yup.InferType<ReturnType<typeof PageSchema<T>>>;

export type PageParams = { take: number; skip: number };
