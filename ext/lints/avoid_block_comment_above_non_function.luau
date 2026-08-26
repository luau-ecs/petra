-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const trivia = require(`@std/syntax/utils/trivia`)
const utils = require(`@std/syntax/utils`)

const name = `avoid_block_comment_above_non_function`
const message =
	`Do not place a block comment directly above a non-function; use a '--' comment or add a blank line.`

--[=[
	ai generated implementation
]=]
const function values_are_functions(values: syntax.CstPunctuated<
	syntax.CstExpr
>): boolean
	if #values == 0 then
		return false
	end

	for _, value in values do
		if utils.isExprFunction(value) == nil then
			return false
		end
	end

	return true
end

--[=[
	ai generated implementation
]=]
const function is_documentable_statement(
	node: syntax.CstNode
): syntax.CstStat?
	const function_statement = utils.isStatFunction(node)
	if function_statement ~= nil then
		return function_statement
	end

	const local_function_statement = utils.isStatLocalFunction(node)
	if local_function_statement ~= nil then
		return local_function_statement
	end

	const type_function_statement = utils.isStatTypeFunction(node)
	if type_function_statement ~= nil then
		return type_function_statement
	end

	const type_alias_statement = utils.isStatTypeAlias(node)
	if type_alias_statement ~= nil then
		return type_alias_statement
	end

	const assignment_statement = utils.isStatAssign(node)
	if
		assignment_statement ~= nil
		and values_are_functions(assignment_statement.values)
	then
		return assignment_statement
	end

	const local_statement = utils.isStatLocal(node)
	if
		local_statement ~= nil
		and values_are_functions(local_statement.values)
	then
		return local_statement
	end

	const const_statement = utils.isStatConst(node)
	if
		const_statement ~= nil
		and values_are_functions(const_statement.values)
	then
		return const_statement
	end

	return nil
end

--[=[
	ai generated implementation
]=]
const function is_non_function_statement(
	node: syntax.CstNode
): syntax.CstStat?
	const statement = utils.isStat(node)
	if
		statement == nil
		or is_documentable_statement(statement) ~= nil
	then
		return nil
	end

	return statement
end

--[=[
	ai generated implementation
]=]
const function directly_above(
	comment: syntax.Trivia,
	node: syntax.CstNode
): boolean
	return comment.location.endLine + 1 == node.location.beginLine
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	return query
		.findAllFromRoot(cst, is_non_function_statement)
		:flatMap(
			--[=[
				ai generated implementation
			]=]
			function(
				statement: syntax.CstStat
			): { lint_types.LintViolation }
				const violations: { lint_types.LintViolation } = {}

				for _, comment in trivia.leftmostTrivia(statement) do
					if
						comment.tag == `blockcomment`
						and directly_above(comment, statement)
					then
						const violation: lint_types.LintViolation = {
							lintname = name,
							location = comment.location,
							message = message,
							severity = `warning`,
							sourcepath = sourcepath,
						}
						table.insert(violations, violation)
					end
				end

				return violations
			end
		).nodes
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
