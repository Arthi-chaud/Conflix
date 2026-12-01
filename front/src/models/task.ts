import * as yup from "yup";

export const TaskProgressSchema = yup
	.object({
		currentItemName: yup.string().nullable().required(),
		percent: yup.number().nullable().required(),
		processedCount: yup.number().nullable().required(),
	})
	.camelCase();

export const RunningTaskSchema = yup
	.object({
		name: yup.string().required(),
		progess: TaskProgressSchema.required(),
	})
	.camelCase();

export const ScannerTasksSchema = yup
	.object({
		currentTask: RunningTaskSchema.required().nullable(),
		pendingTasks: yup.array(yup.string().required()).required(),
	})
	.camelCase();

export type TaskProgress = yup.InferType<typeof TaskProgressSchema>;
export type RunningTask = yup.InferType<typeof RunningTaskSchema>;
export type ScannerTasks = yup.InferType<typeof ScannerTasksSchema>;
