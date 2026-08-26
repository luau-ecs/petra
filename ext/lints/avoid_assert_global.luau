-- ai generated codee

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const printer = require(`@std/syntax/printer`)
const query = require(`@std/syntax/query`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)

const name = `avoid_assert_global`
const message =
	`Avoid using the 'assert' global, use 'error' instead.`

--[=[
	ai generated implementation
]=]
const function is_silenced_assert_call(
	call: syntax.CstExprCall
): syntax.CstExprGlobal?
	const group = utils.isExprGroup(call.func)
	if group == nil then
		return nil
	end

	const global = utils.isExprGlobal(group.expression)
	if global == nil or global.name.text ~= `assert` then
		return nil
	end

	return global
end

--[=[
	ai generated implementation
]=]
const function assert_call_global(
	call: syntax.CstExprCall
): syntax.CstExprGlobal?
	const global = utils.isExprGlobal(call.func)
	if global == nil or global.name.text ~= `assert` then
		return nil
	end

	return global
end

--[=[
	ai generated implementation
]=]
const function statement_fix(call: syntax.CstExprCall): string?
	const condition = call.arguments[1]
	if condition == nil then
		return nil
	end

	const message_expression = call.arguments[2]
	const error_message = if message_expression == nil
		then `"assertion failed!"`
		else printer.printNode(message_expression)

	return `if not ({printer.printNode(condition)}) then (error)({error_message}) end`
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const silenced: { [syntax.CstExprGlobal]: true? } = {}
	const calls_by_global: { [syntax.CstExprGlobal]: syntax.CstExprCall } =
		{}
	const statement_calls: { [syntax.CstExprCall]: true? } = {}

	for _, call in query.findAllFromRoot(cst, utils.isExprCall).nodes do
		const silenced_global = is_silenced_assert_call(call)
		if silenced_global ~= nil then
			silenced[silenced_global] = true
		end

		const global = assert_call_global(call)
		if global ~= nil then
			calls_by_global[global] = call
		end
	end

	for _, node in
		query.findAllFromRoot(cst, utils.isTypeTypeof).nodes
	do
		const call = node.expression
		if call.tag ~= `call` then
			continue
		end
		const assert_call = assert_call_global(call)
		if not assert_call then
			continue
		end
		silenced[assert_call] = true
	end

	for _, statement in
		query.findAllFromRoot(cst, utils.isStatExpr).nodes
	do
		const call = utils.isExprCall(statement.expression)
		if call ~= nil then
			statement_calls[call] = true
		end
	end

	return query
		.findAllFromRoot(cst, utils.isExprGlobal)
		:filter(function(global: syntax.CstExprGlobal): boolean
			return global.name.text == `assert`
				and silenced[global] ~= true
		end)
		:mapToArray(
			function(
				global: syntax.CstExprGlobal
			): lint_types.LintViolation
				const violation: lint_types.LintViolation = {
					lintname = name,
					location = global.name.location,
					message = message,
					severity = `warning`,
					sourcepath = sourcepath,
				}

				const call = calls_by_global[global]
				if call ~= nil and statement_calls[call] then
					const fix = statement_fix(call)
					if fix ~= nil then
						violation.suggestedfix = {
							location = call.location,
							fix = fix,
						}
					end
				end

				return violation
			end
		)
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
