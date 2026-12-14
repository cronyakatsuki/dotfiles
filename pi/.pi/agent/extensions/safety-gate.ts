/**
 * safety-gate — mechanical permission layer for pi (v2, 2026-12-14)
 *
 * The prompt-level policy (MEMORY.md: "always ask before changing anything")
 * proved steamrollable on 2026-12-14 (I wrote a file into the user's
 * quickshell config without approval). This extension is the MECHANICAL
 * enforcement of that policy: every risky tool call asks first, and the
 * only "yes" that counts is the one in the dialog.
 *
 * Gates, all on `tool_call` (covers direct model calls AND nested calls
 * from codemode's tools.*):
 *
 * 1. Bash danger gate — commands matching dangerousPatterns ask first.
 * 2. Bash write gate — commands that write files (redirects, tee, sed -i,
 *    cp/mv/install/patch/...) ask first, so the write gate can't be
 *    sidestepped with `echo x > file`.
 * 3. Sensitive read gate — reading (tool OR bash) anything secret-shaped
 *    (.env, keys, tokens, auth files, password stores) asks first; the
 *    worst paths (.ssh/, .gnupg/) are hard-blocked for reads too.
 * 4. Universal write gate — write/edit to ANY path asks first, except the
 *    writeAllowlist (scratch like /tmp). This is the rule from 2026-12-14.
 *
 * Prompts offer "Always (this session)" per exact command/path so long
 * tasks don't fatigue the user into rubber-stamping. Without a UI
 * everything above is BLOCKED (fail-closed).
 *
 * Third layer, unchanged and downstream of this one: safe-edit-backup.ts
 * takes timestamped backups and runs the secret-scan/commitizen/approval
 * git pipeline on whatever gets approved here.
 *
 * Config: ~/.pi/agent/config/safety-gate.json (merged over the defaults
 * below; a partial file is fine). Restart pi to apply.
 *
 * Adapted from /usr/lib/pi/examples/extensions/permission-gate.ts and
 * protected-paths.ts. Original 2026-11-18; universal write gate 2026-12-14.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

interface SafetyGateConfig {
	dangerousPatterns: string[]; // bash: run asks first
	bashWritePatterns: string[]; // bash that writes files: run asks first
	sensitiveReadPatterns: string[]; // path-shaped regexes; matching reads ask first
	blockedPaths: string[]; // substrings; read AND write hard-blocked
	protectedPaths: string[]; // substrings; read AND write ask first
	confirmAllWrites: boolean; // write/edit asks for every path outside the allowlist
	writeAllowlist: string[]; // substrings; writes here go through without asking
	blockWhenNoUI: boolean; // no dialog available: block instead of proceed
}

const DEFAULT_CONFIG: SafetyGateConfig = {
	dangerousPatterns: [
		// deletion / recursion
		String.raw`\brm\s+(-[a-z]*[rvf]|--recursive)`,
		String.raw`\brmdir\b`,
		// privilege / system modification
		String.raw`\bsudo\b`,
		String.raw`\bdoas\b`,
		// disk destruction
		String.raw`\bdd\b.*\bof=`,
		String.raw`\bmkfs`,
		String.raw`\bshred\b`,
		// dangerous perms
		String.raw`\b(chmod|chown)\b.*\b777\b`,
		// destructive git
		String.raw`\bgit\s+push\b.*(--force|-f)\b`,
		String.raw`\bgit\s+reset\s+--hard\b`,
		String.raw`\bgit\s+clean\s+(-[a-z]*f|--force)`,
		// package removal (installs go through -S without a prompt; removals are riskier)
		String.raw`\b(pacman|apt|dnf|zypper)\b.*\s(-R|--remove)`,
		String.raw`\bpip\s+uninstall\b`,
		String.raw`\bnpm\s+uninstall\b`,
		// service shutdown
		String.raw`\bsystemctl\s+(disable|stop|mask)\b`,
	],
	bashWritePatterns: [
		// shell redirects (but not fd dupes like 2>&1 / 2>/dev/null: those
		// have & or a digit right before the >)
		String.raw`(^|[^&\d])>>?\s*\S`,
		// explicit file writers / movers
		String.raw`\btee\b`,
		String.raw`\bsed\b.*(\s-i\b|--in-place)`,
		String.raw`\bcp\s+`,
		String.raw`\bmv\s+`,
		String.raw`\binstall\s+`,
		String.raw`\bpatch\s+`,
		String.raw`\btruncate\s+`,
		String.raw`\bln\s+(-[a-z]*s|-.*\s)?\S+\s+\S+`,
		// heredocs write wherever the redirect points
		String.raw`<<-?\s*['"]?\w+['"]?\s*$`,
	],
	sensitiveReadPatterns: [
		// env / secret files
		String.raw`\.env\b`,
		String.raw`\.env\.`,
		// keys / certs
		String.raw`\bid_(rsa|dsa|ecdsa|ed25519)\b`,
		String.raw`\.(pem|key|p12|pfx|kdbx)\b`,
		// auth / token files
		String.raw`auth\.json`,
		String.raw`kagi-api\.json`,
		String.raw`[-_.]token\b`,
		String.raw`\.netrc\b`,
		String.raw`credentials?\b`,
		String.raw`passwords?\b`,
		// browser / session stores
		String.raw`cookies\.sqlite`,
		String.raw`logins\.json`,
		// the ssh/gpg homes are handled by blockedPaths; kept out of here
	],
	blockedPaths: [".ssh/", ".gnupg/"],
	protectedPaths: [".env", "node_modules/", "/etc/"],
	confirmAllWrites: true,
	writeAllowlist: ["/tmp/", "/dev/null"],
	blockWhenNoUI: true,
};

function loadConfig(): SafetyGateConfig {
	const configPath = join(homedir(), ".pi/agent/config/safety-gate.json");
	try {
		const raw = JSON.parse(readFileSync(configPath, "utf8"));
		// merge over defaults so a partial config still works
		return { ...DEFAULT_CONFIG, ...raw };
	} catch {
		return DEFAULT_CONFIG; // missing or broken config → defaults
	}
}

export default function (pi: ExtensionAPI) {
	const cfg = loadConfig();
	const danger = cfg.dangerousPatterns.map((p) => new RegExp(p, "i"));
	const writes = cfg.bashWritePatterns.map((p) => new RegExp(p, "i"));
	const sensitive = cfg.sensitiveReadPatterns.map((p) => new RegExp(p, "i"));

	// "Always (this session)" remembering: exact command text or exact path
	const approved = new Set<string>();

	// one prompt per tool call no matter how many gates it tripped
	async function confirmOnce(
		label: string,
		detail: string,
		approvalKey: string,
		ctx: { hasUI: boolean; ui: { select(msg: string, options: string[]): Promise<string | undefined> } },
	): Promise<boolean> {
		if (approved.has(approvalKey)) return true;
		if (!ctx.hasUI) {
			if (cfg.blockWhenNoUI) return false;
			return true;
		}
		const choice = await ctx.ui.select(
			`⚠️ safety-gate: ${label}\n\n  ${detail}\n\nAllow?`,
			["Yes", "Always (this session)", "No"],
		);
		if (choice === "Always (this session)") approved.add(approvalKey);
		return choice === "Yes" || choice === "Always (this session)";
	}

	pi.on("tool_call", async (event, ctx) => {
		const tool = event.toolName;
		// the input union only carries each key for its own tool, so I read it
		// through this shape and coerce below
		type ToolInput = { command?: unknown; path?: unknown; filePath?: unknown; file?: unknown };
		const input = (event.input ?? {}) as ToolInput;
		const deny = (reason: string) => ({ block: true as const, reason: `safety-gate: ${reason}` });

		// ---- bash: danger + write + sensitive-read, one combined prompt ----
		if (tool === "bash") {
			const command = String(input.command ?? "");
			const hits: string[] = [];
			if (danger.some((p) => p.test(command))) hits.push("potentially destructive command");
			if (writes.some((p) => p.test(command))) hits.push("command writes to files");
			if (sensitive.some((p) => p.test(command))) hits.push("command touches secret-shaped paths");
			if (hits.length === 0) return undefined;

			const ok = await confirmOnce(hits.join(" + "), command, `bash:${command}`, ctx);
			if (!ok) return deny(`blocked by user (${hits.join(", ")})`);
			return undefined;
		}

		// ---- write / edit: confirm everything outside the allowlist ----
		if (tool === "write" || tool === "edit") {
			const path = String(input.path ?? "");
			if (!path) return undefined;

			if (cfg.blockedPaths.some((p) => path.includes(p))) {
				if (ctx.hasUI) ctx.ui.notify(`safety-gate: blocked write to forbidden path: ${path}`, "warning");
				return deny(`path "${path}" is forbidden`);
			}
			if (cfg.writeAllowlist.some((p) => path.includes(p))) return undefined;

			const protectedHit = cfg.protectedPaths.some((p) => path.includes(p));
			if (cfg.confirmAllWrites || protectedHit) {
				const ok = await confirmOnce(
					protectedHit ? `write to protected path (${tool})` : `write to file (${tool})`,
					path,
					`write:${path}`,
					ctx,
				);
				if (!ok) return deny(`write to "${path}" blocked by user`);
			}
			return undefined;
		}

		// ---- reads: only secret-shaped paths ask; worst ones are blocked ----
		const readTools = ["read", "read_symbol", "read_enclosing"];
		if (readTools.includes(tool)) {
			const path = String(input.path ?? input.filePath ?? input.file ?? "");
			if (!path) return undefined;

			if (cfg.blockedPaths.some((p) => path.includes(p))) {
				if (ctx.hasUI) ctx.ui.notify(`safety-gate: blocked read of forbidden path: ${path}`, "warning");
				return deny(`read of "${path}" is forbidden`);
			}
			const sensitiveHit = sensitive.some((p) => p.test(path));
			const protectedHit = cfg.protectedPaths.some((p) => path.includes(p));
			if (sensitiveHit || protectedHit) {
				const ok = await confirmOnce(
					sensitiveHit ? "read of secret-shaped path" : "read of protected path",
					path,
					`read:${path}`,
					ctx,
				);
				if (!ok) return deny(`read of "${path}" blocked by user`);
			}
			return undefined;
		}

		return undefined;
	});
}
