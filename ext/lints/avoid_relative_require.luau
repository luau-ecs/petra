const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `avoid_relative_require`

const function get_relative_require_path(
	call: syntax.CstExprCall
): syntax.CstExprConstantString?
	const global = utils.isExprGlobal(call.func)
	if not global then
		return nil
	end

	if global.name.text ~= `require` then
		return nil
	end

	const argument = call.arguments[1]
	if not argument then
		return nil
	elseif argument.tag ~= `string` then
		return nil
	elseif argument.quoteStyle == `block` then
		return nil
	end

	const text = argument.value.text

	if string.byte(text) == string.byte(`@`) then
		for _, component in path.parse(string.sub(text, 2)).parts do
			if component == `..` then
				return argument
			end
		end
		return nil
	end

	return argument
end

const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const problematic: { [syntax.CstExprConstantString]: true? } = {}

	for _, call in query.findAllFromRoot(cst, utils.isExprCall).nodes do
		const relative_string = get_relative_require_path(call)
		if relative_string ~= nil then
			problematic[relative_string] = true
		end
	end

	const reason = if sourcepath
			and path.basename(sourcepath) == `init.luau`
		then `Avoid relative require calls ('./' or '../'), please access the same path with require('@alias/path') or require('@self/path') instead.`
		else `Avoid relative require calls ('./' or '../'), please access the same path with require('@alias/path') instead.`

	return query
		.findAllFromRoot(cst, utils.isExprConstantString)
		:filter(
			function(
				string_node: syntax.CstExprConstantString
			): boolean
				return not not problematic[string_node]
			end
		)
		:mapToArray(
			function(
				string_node: syntax.CstExprConstantString
			): lint_types.LintViolation
				return {
					lintname = name,
					location = string_node.location,
					message = reason,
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
