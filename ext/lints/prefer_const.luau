-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const visitor = require(`@std/syntax/visitor`)

const name = `prefer_const`
const message =
	`Local declaration is never reassigned; use 'const' instead.`
const severity: lint_types.severity = `warning`

--[=[
	ai generated implementation
]=]
const function assigned_local(
	expression: syntax.CstExpr
): syntax.CstLocal?
	return if expression.tag == `local`
		then expression[`local`]
		else nil
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const declarations: { syntax.CstStatLocal } = {}
	const reassigned: { [syntax.CstLocal]: true? } = {}
	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitStatLocalDeclaration = function(
		statement: syntax.CstStatLocal
	): boolean
		if statement.equals ~= nil then
			table.insert(declarations, statement)
		end
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitStatAssign = function(
		statement: syntax.CstStatAssign
	): boolean
		for _, target in statement.variables do
			const binding = assigned_local(target)
			if binding ~= nil then
				reassigned[binding] = true
			end
		end
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitStatCompoundAssign = function(
		statement: syntax.CstStatCompoundAssign
	): boolean
		const binding = assigned_local(statement.variable)
		if binding ~= nil then
			reassigned[binding] = true
		end
		return true
	end

	-- A function statement can target a previously declared local.
	--[=[
		ai generated implementation
	]=]
	walker.visitStatFunction = function(
		statement: syntax.CstStatFunction
	): boolean
		const binding = assigned_local(statement.name)
		if binding ~= nil then
			reassigned[binding] = true
		end
		return true
	end

	visitor.visitBlock(cst, walker)

	const violations: { lint_types.LintViolation } = {}
	for _, declaration in declarations do
		local can_be_const = true
		for _, binding in declaration.variables do
			if reassigned[binding] == true then
				can_be_const = false
				break
			end
		end

		if can_be_const then
			table.insert(violations, {
				lintname = name,
				location = declaration.localKeyword.location,
				message = message,
				severity = severity,
				sourcepath = sourcepath,
				suggestedfix = {
					fix = `const`,
				},
			})
		end
	end

	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
