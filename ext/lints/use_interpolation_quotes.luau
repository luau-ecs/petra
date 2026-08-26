const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `use_interpolation_quotes`

const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	return query
		.findAllFromRoot(cst, utils.isExprConstantString)
		:filter(
			function(
				string_node: syntax.CstExprConstantString
			): boolean
				-- blocks behave completely differently in what they allow
				-- to parse, so we're going to leave them out of the
				-- picture for now
				return (string_node.quoteStyle ~= `interp`)
					and string_node.quoteStyle ~= `block`
			end
		)
		:mapToArray(
			function(
				string_node: syntax.CstExprConstantString
			): lint_types.LintViolation
				local text = string_node.value.text

				text = string.gsub(text, `\``, `\\\``)
				text = string.gsub(text, `\{`, `\\\{`)

				return {
					lintname = name,
					location = string_node.location,
					message = `Please use interpolation quotes (\`\`) instead.`,
					severity = `warning`,
					sourcepath = sourcepath,
					suggestedfix = {
						fix = `\`{text}\``,
					},
				}
			end
		)
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
