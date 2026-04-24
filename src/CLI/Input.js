import fs from "node:fs";

export const promptLine = prompt => () => {
	fs.writeSync(1, prompt);

	const bytes = [];
	const buffer = Buffer.alloc(1);

	while (true) {
		let readCount = 0;

		try {
			readCount = fs.readSync(0, buffer, 0, 1, null);
		} catch (error) {
			// Some terminals expose stdin in non-blocking mode and can throw EAGAIN
			// when no byte is available yet. Keep waiting for input instead of crashing.
			if (error != null && error.code === "EAGAIN") {
				continue;
			}

			throw error;
		}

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
