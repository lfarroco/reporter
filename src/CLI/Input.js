import fs from "node:fs";

const decodeKey = bytes => {
	if (bytes.length === 0) {
		return "";
	}

	const first = bytes[0];

	// Ctrl-C
	if (first === 3) {
		return "0";
	}

	// Enter (carriage return or newline)
	if (first === 13 || first === 10) {
		return "enter";
	}

	// ANSI escape sequences for arrows.
	if (first === 27 && bytes.length >= 3 && bytes[1] === 91) {
		switch (bytes[2]) {
			case 65:
				return "up";
			case 66:
				return "down";
			case 67:
				return "right";
			case 68:
				return "left";
			default:
				return "";
		}
	}

	return Buffer.from(bytes).toString("utf8");
};

// Read a single character from stdin without requiring Enter.
// Puts the TTY into raw mode for the duration of the read.
export const readKey = () => {
	const isTTY = process.stdin.isTTY;
	const wasRaw = isTTY ? process.stdin.isRaw : false;

	if (isTTY) {
		process.stdin.setRawMode(true);
	}

	const buffer = Buffer.alloc(8); // enough for UTF-8 chars and simple ANSI escapes
	let readCount = 0;

	while (true) {
		try {
			readCount = fs.readSync(0, buffer, 0, buffer.length, null);
			if (readCount <= 0) {
				continue;
			}
			break;
		} catch (error) {
			if (error != null && error.code === "EAGAIN") {
				continue;
			}
			throw error;
		}
	}

	if (isTTY) {
		process.stdin.setRawMode(wasRaw);
	}

	return decodeKey(Array.from(buffer.subarray(0, readCount)));
};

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
