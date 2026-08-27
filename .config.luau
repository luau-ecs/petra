type RuleName = string

type LuteConfig = {
	lint: {
		-- Array of globs (.gitignore style) to EXEMPT from linting
		ignores: { string }?,
		-- Table of string:unknown pairs; globals are passed down to each rule
		globals: { [string]: unknown }?,
		-- Array of paths from which to load local lint rules (similar to -r CLI option)
		rulepaths: { string }?,
		-- Specify per-rule options and overrides
		ruleconfigs: {
			[RuleName]: {
				-- Array of globs (.gitignore style) that are EXEMPT from this rule
				ignores: { string }?,
				-- Override a rule's default severity
				severity: ("warning" | "error" | "info" | "hint")?,
				-- Pass custom options through to a rule;
				-- see specific rule's implementation / docs for expected options structure
				options: { [string]: unknown }?,
				-- Disable a rule
				off: boolean?,
			},
		}?,
	}?,
	check: {
		definitions: {
			[string]: string,
		}?,
	}?,
}

const lute_config: LuteConfig = {
	lint = {
		rulepaths = {
			`./ext/lints/`,
		},
		ignores = {},
		ruleconfigs = {
			--[[disable all of the lute lints because theyre a bit broken]]

			global_function_in_scope = { off = true },
			almost_swapped = { off = true },
			constant_table_comparison = { off = true },
			divide_by_zero = { off = true },
			duplicate_keys = { off = true },
			empty_if_block = { off = true },
			no_any = { off = true },
			parenthesized_conditions = { off = true },
			reassigned_parameter = { off = true },
			unused_variable = { off = true },
		},
	},
}

return {
	luau = {
		languagemode = `strict`,

		lint = {
			[`*`] = true,
			[`LocalUnused`] = false,
		},

		aliases = {
			src = `./src/`,
		},
	},
	lute = lute_config,
}
