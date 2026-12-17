/*---------------------------------------------------------------------------------------------
 *  Copyright (c) Microsoft Corporation. All rights reserved.
 *  Licensed under the MIT License. See License.txt in the project root for license information.
 *--------------------------------------------------------------------------------------------*/

import { spawnSync } from 'child_process';
import fs from 'fs';
import path from 'path';

/**
 * Highest symbol versions that a packaged binary may require. x64 links libc++ statically, so it
 * runs on Debian 10, Ubuntu 20.04 and RHEL 8; ARM uses the libstdc++ of GCC 10 (Debian 11, Ubuntu 20.04).
 */
const maxVersions: Readonly<Record<string, string>> = { GLIBC: '2.28', GLIBCXX: process.env['MAX_GLIBCXX'] ?? '3.4.25' };

/** Prebuilt binaries from npm that only affect an optional feature (the Microsoft account broker). */
const ignoredFiles = new Set(['libmsalruntime.so']);

function isElf(file: string): boolean {
	const fd = fs.openSync(file, 'r');
	try {
		const magic = Buffer.alloc(4);
		fs.readSync(fd, magic, 0, 4, 0);
		return magic.equals(Buffer.from([0x7f, 0x45, 0x4c, 0x46]));
	} finally {
		fs.closeSync(fd);
	}
}

function isNewer(version: string, max: string): boolean {
	return version.localeCompare(max, 'en', { numeric: true }) > 0;
}

const [packageDir, objdump] = process.argv.slice(2);
const errors: string[] = [];
let checked = 0;

for (const entry of fs.readdirSync(packageDir, { recursive: true, withFileTypes: true })) {
	const file = path.join(entry.parentPath, entry.name);
	if (!entry.isFile() || ignoredFiles.has(entry.name) || !isElf(file)) {
		continue;
	}
	const result = spawnSync(objdump, ['-T', file], { encoding: 'utf8', maxBuffer: 512 * 1024 * 1024 });
	if (result.status !== 0 && /not a dynamic object|no dynamic symbol table/.test(result.stderr)) {
		continue; // Statically linked: needs no glibc from the system.
	}
	if (result.status !== 0) {
		errors.push(`${file}: objdump failed: ${result.stderr || result.error}`);
		continue;
	}
	checked++;
	const newer = new Set<string>();
	for (const { groups } of result.stdout.matchAll(/\b(?<library>GLIBC|GLIBCXX)_(?<version>\d+(?:\.\d+)+)/g)) {
		if (isNewer(groups!.version, maxVersions[groups!.library])) {
			newer.add(`${groups!.library}_${groups!.version}`);
		}
	}
	if (newer.size) {
		errors.push(`${file}: requires ${[...newer].join(', ')}`);
	}
}

if (errors.length || !checked) {
	console.error(`Incompatible binaries in ${packageDir}:\n${errors.join('\n') || 'no binaries found'}`);
	process.exit(1);
}
console.log(`${checked} binaries need at most GLIBC ${maxVersions.GLIBC} and GLIBCXX ${maxVersions.GLIBCXX}`);
