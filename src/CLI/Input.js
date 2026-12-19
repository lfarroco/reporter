import fs from "node:fs";

const readByte = () => {
	const buffer = Buffer.alloc(1);
	while (true) {
		try {
			const count = fs.readSync(0, buffer, 0, 1, null);
			if (count <= 0) {
				continue;
			}
			return buffer[0];
		} catch (error) {
			if (error != null && error.code === "EAGAIN") {
				continue;
			}
			throw error;
		}
	}
};

const decodeKey = bytes => {
	if (bytes.length === 0) {
		return "";
	}

	const first = bytes[0];

	if (first === 3) {
		return "0";
	}

	if (first === 13 || first === 10) {
		return "enter";
	}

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

export const randomSeed = () => (Date.now() % 9973) | 0;

export const readKey = () => {
	const isTTY = process.stdin.isTTY;
	const wasRaw = isTTY ? process.stdin.isRaw : false;

	if (isTTY) {
		process.stdin.setRawMode(true);
	}

	const first = readByte();
	const bytes = [first];

	if (first === 27) {
		const second = readByte();
		bytes.push(second);
		if (second === 91) {
			bytes.push(readByte());
		}
	}

	if (isTTY) {
		process.stdin.setRawMode(wasRaw);
	}

	return decodeKey(bytes);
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
