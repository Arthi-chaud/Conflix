export type Props = {
	value: number;
	maxValue: number;
	onChange: (newValue: number) => void;
	disabled?: boolean;
	marks: [string, number][];
};
