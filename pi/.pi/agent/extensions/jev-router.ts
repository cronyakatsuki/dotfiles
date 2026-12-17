/**
 * Jev router — a virtual model (`jev/auto`) that plans on a strong model and implements on a cheap one.
 *
 * Adapted from /usr/lib/pi/examples/extensions/jev-router.ts to this user's model set:
 *
 * - The Jev classifier (opencode/jev-1.14, fallback opencode/jev-1.13-free) rates every new user
 *   request into one of five tiers (reworked 2026-12-15 from 2 months of usage + cost data):
 *     trivial  -> opencode-go/glm-5.3-flash       (plans AND implements, stays put)
 *     teach    -> opencode-go/deepseek-v4.1-flash (explaining/reviewing the user's own code;
 *                                                  same model as routine — the tier exists to keep
 *                                                  teaching OUT of `hard`. Upgrade path: TEACH const
 *                                                  -> "claude-sonnet-5-5" on opencode/Zen, manual pick)
 *     routine  -> opencode-go/deepseek-v4.1-flash (1214 build; plans AND implements, stays put)
 *     hard     -> opencode-go/kimi-k3.1-pro       (multi-cause/unclear-repro debugging only; strict
 *                                                  wording keeps ordinary debugging in routine)
 *     frontier -> opencode/gpt-6.2-sol plans, then after the first successful edit/write the
 *                 rest of the turn switches to opencode-go/kimi-k3.1-pro (single cache miss).
 *                 System-risk work (boot/kernel/suspend/storage/systemd/NixOS) belongs here.
 * - Thresholds: `frontier` wins at >= 0.35 even when not top-ranked (missing a system-risk case
 *   costs a broken machine; over-routing a borderline case costs cents). Other tiers need the
 *   top rank at >= 0.5. Classifier unavailable/uncertain -> `routine`.
 * - Compaction/summary and other out-of-loop (`direct`) requests go to opencode-go/glm-5.3-flash.
 *
 * The phase is router state: Pi stores it on the session branch, so it follows the session tree
 * and survives compaction. Every user request is reclassified; continuations and retries retain
 * the current request's model. The selected thinking level passes through to the chosen model.
 *
 * Requires opencode credentials (OPENCODE_API_KEY). Select with: --model jev/auto or /model.
 */

import type { Message } from "@earendil-works/pi-ai";
import type { ExtensionAPI, ExtensionContext, ModelRoute, ModelRouteRequest } from "@earendil-works/pi-coding-agent";

/** Providers as they appear in enabledModels (e.g. "opencode/gpt-6.2-sol"). */
const GO = "opencode-go";
const ZEN = "opencode";

const TRIVIAL = "glm-5.3-flash";
const ROUTINE = "deepseek-v4.1-flash";
const HARD = "kimi-k3.1-pro";
const FRONTIER = "gpt-6.2-sol";
const CHEAP = "glm-5.3-flash";

/** Tools whose successful result means implementation has started. */
const EDIT_TOOLS = new Set(["edit", "write"]);

type Tier = "trivial" | "teach" | "routine" | "hard" | "frontier";

interface JevState {
	phase: "plan" | "build";
	/** Model handling the current phase. */
	model: string;
}

type JevRequest = ModelRouteRequest<JevState>;

function routeTo(request: JevRequest, ctx: ExtensionContext, provider: string, id: string, state?: JevState): ModelRoute<JevState> {
	const model = ctx.modelRegistry.find(provider, id);
	if (!model) throw new Error(`Model ${provider}/${id} is not in the catalog`);
	return { model, thinkingLevel: request.thinkingLevel, state };
}

function lastUserText(messages: readonly Message[]): string {
	const content = messages.filter((message) => message.role === "user").at(-1)?.content ?? "";
	if (typeof content === "string") return content;
	return content.flatMap((block) => (block.type === "text" ? [block.text] : [])).join("\n");
}

/** Whether a tool call since the last user message edited a file successfully. */
function editedThisTurn(messages: readonly Message[]): boolean {
	const lastUser = messages.findLastIndex((message) => message.role === "user");
	return messages
		.slice(lastUser + 1)
		.some((message) => message.role === "toolResult" && EDIT_TOOLS.has(message.toolName) && !message.isError);
}

/** Tier for a new user request: rated by Jev, `routine` when unavailable or uncertain. */
async function chooseTier(request: JevRequest, ctx: ExtensionContext): Promise<Tier> {
	const jev =
		ctx.modelRegistry.findOfType("classifier", "opencode", "jev-1.14") ??
		ctx.modelRegistry.findOfType("classifier", "opencode", "jev-1.13-free");
	if (!jev) return "routine";
	const result = await ctx.modelRegistry.classify(
		jev,
		{
			state: { prompt: lastUserText(request.messages).slice(0, 16_000) },
			questions: {
				tier: {
					type: "choice",
					instructions: "How demanding is the software engineering work requested in `prompt`?",
					criteria: {
						trivial:
							"Typos, small config or text edits, quick factual questions, running or explaining a single command, simple file inspections",
						teach:
							"Explaining how code, APIs, tools or system concepts work; reviewing or critiquing code the user wrote themselves; guiding the user step by step to write their own code (error explanations, next-step advice, docs pointers)",
						routine:
							"Ordinary features and non-trivial but contained coding work; basic debugging with a single likely cause in one subsystem (config fix, script bug, log reading, a failing command) where mistakes are cheap and reversible",
						hard:
							"Difficult debugging with multiple plausible causes, unclear reproduction, or an environment-dependent failure; subtle design decisions; cross-cutting changes across several files or modules; performance or race-condition analysis",
						frontier:
							"System-level work where a mistake can persist, cascade, or break the machine later — boot chain, kernel/driver, suspend/power, storage/filesystems, systemd units, NixOS flakes, package-manager surgery; high-stakes architecture; genuinely novel reasoning",
					},
				},
			},
		},
		{ signal: request.signal },
	);
	const answer = result.stopReason === "stop" ? result.answers.tier : undefined;
	if (answer?.type !== "choice") return "routine";
	const probs = answer.probabilities as Partial<Record<Tier, number>>;
	const get = (tier: Tier) => probs[tier] ?? 0;
	// System-risk bias: pick frontier whenever it is plausibly right, not only when top-ranked.
	if (get("frontier") >= 0.35) return "frontier";
	const ranked = (["hard", "teach", "routine", "trivial"] as Tier[])
		.map((tier) => [tier, get(tier)] as const)
		.sort((a, b) => b[1] - a[1]);
	return ranked[0][1] >= 0.5 ? ranked[0][0] : "routine";
}

/** Initial router state for a tier. */
function tierState(tier: Tier): JevState {
	if (tier === "trivial") return { phase: "build", model: TRIVIAL };
	if (tier === "teach") return { phase: "build", model: ROUTINE };
	if (tier === "routine") return { phase: "build", model: ROUTINE };
	if (tier === "hard") return { phase: "build", model: HARD };
	return { phase: "plan", model: FRONTIER };
}

export default function (pi: ExtensionAPI) {
	pi.registerVirtualModel<JevState>({
		provider: "jev",
		id: "auto",
		name: "Auto (Jev)",
		thinkingLevels: ["off", "low", "medium", "high", "xhigh"],
		async route(request, ctx) {
			// Compaction summaries and other out-of-loop requests go to the cheap model.
			if (request.reason === "direct") return routeTo(request, ctx, GO, CHEAP);

			const state = request.state;
			if (!state || request.reason === "user") {
				const tier = await chooseTier(request, ctx);
				return routeTo(request, ctx, tier === "frontier" ? ZEN : GO, tierState(tier).model, tierState(tier));
			}

			// Frontier planning model made the first edit: hand the rest of the turn to kimi.
			if (state.phase === "plan" && state.model === FRONTIER && editedThisTurn(request.messages)) {
				return routeTo(request, ctx, GO, HARD, { phase: "build", model: HARD });
			}
			const provider = state.model === FRONTIER ? ZEN : GO;
			return routeTo(request, ctx, provider, state.model, state);
		},
	});
}
