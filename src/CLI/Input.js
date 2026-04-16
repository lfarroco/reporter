import fs from "node:fs";

export const promptLine = prompt => () => {
	fs.writeSync(1, prompt);

	const bytes = [];
	const buffer = Buffer.alloc(1);

	while (true) {
		const readCount = fs.readSync(0, buffer, 0, 1, null);

		if (readCount === 0) {
			break;
		}

		const byte = buffer[0];

		if (byte === 10) {
			break;
		}

		if (byte !== 13) {
			bytes.push(byte);
		}
	}

	return Buffer.from(bytes).toString("utf8");
};
