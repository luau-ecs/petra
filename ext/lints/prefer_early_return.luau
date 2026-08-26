-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `prefer_early_return`
const message =
	`Function body is wrapped in a single conditional without an else branch. Invert the condition, return early, and move the main logic to the top level.`
const default_maximum_statements = 1
const severity: lint_types.severity = `warning`

--[=[
	ai generated implementation
]=]
const function maximum_statements(
	context: lint_types.RuleContext
): number
	const configured = context.options.maximum_statements
	if
		type(configured) ~= `number`
		or configured < 0
		or configured ~= configured
	then
		return default_maximum_statements
	end

	return configured
end

--[=[
	ai generated implementation
]=]
const function lonely_if_statement(
	function_expression: syntax.CstExprFunction
): syntax.CstStatIf?
	const statements = function_expression.body.statements
	if #statements ~= 1 then
		return nil
	end

	const if_statement = utils.isStatIf(statements[1])
	if
		if_statement == nil
		or #if_statement.elseifs > 0
		or if_statement.elseBlock ~= nil
	then
		return nil
	end

	return if_statement
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	context: lint_types.RuleContext
): { lint_types.LintViolation }
	const violations: { lint_types.LintViolation } = {}
	const allowed_statements = maximum_statements(context)

	for _, function_expression in
		query.findAllFromRoot(cst, utils.isExprFunction).nodes
	do
		const if_statement = lonely_if_statement(function_expression)
		if
			if_statement == nil
			or #if_statement.thenBlock.statements
				<= allowed_statements
		then
			continue
		end

		table.insert(violations, {
			lintname = name,
			location = function_expression.body.location,
			message = message,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
