const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `avoid_error_global`
const message =
	`Avoid calling the 'error' global, raise errors with dedicated alarm handling when possible. (error)(msg) to silence.`

const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	return query
		.findAllFromRoot(cst, utils.isExprCall)
		:filter(function(call: syntax.CstExprCall): boolean
			const func = call.func
			if func.tag ~= `global` then
				return false
			end

			return func.name.text == `error`
		end)
		:mapToArray(
			function(
				call: syntax.CstExprCall
			): lint_types.LintViolation
				return {
					lintname = name,
					location = call.func.location,
					message = message,
					severity = `warning`,
					sourcepath = sourcepath,
				}
			end
		)
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
