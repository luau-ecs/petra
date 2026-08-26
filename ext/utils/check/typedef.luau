const syntax = require(`@std/syntax`)
const path = require(`@std/path`)

export type CheckOpts = {
	read virtual_parent: path.Pathlike?,
	read run_lint_checks: boolean?,
}

export type TypeError = {
	read span: syntax.Span,
	read reason: string,
	read source_path: string?,
}

export type Lint = {
	read span: syntax.Span,
	read reason: string,
	read lint_name: string,
	read source_path: string?,
}

export type CheckResult = {
	read type_errors: { TypeError },
	read lint_warnings: { Lint },
	read lint_errors: { Lint },
}

return table.freeze({})
