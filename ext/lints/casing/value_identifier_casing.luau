-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)
const visitor = require(`@std/syntax/visitor`)

const name = `value_identifier_casing`
const severity: lint_types.severity = `warning`

--[=[
	ai generated implementation
]=]
const function is_snake_case(identifier: string): boolean
	return identifier == `_`
		or (
			string.lower(identifier) == identifier
			and string.match(identifier, `^_*[a-z][a-z0-9_]*$`)
				~= nil
		)
end

--[=[
	ai generated implementation
]=]
const function is_screaming_snake_case(identifier: string): boolean
	return string.upper(identifier) == identifier
		and string.match(identifier, `^_*[A-Z][A-Z0-9_]*$`) ~= nil
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	const violations: { lint_types.LintViolation } = {}
	const checked_bindings: { [syntax.CstLocal]: true? } = {}

	--[=[
		ai generated implementation
	]=]
	const function report(token: syntax.CstToken<string>): ()
		table.insert(violations, {
			lintname = name,
			location = token.location,
			message = `Identifier '{token.text}' must use snake_case or SCREAMING_SNAKE_CASE.`,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	--[=[
		ai generated implementation
	]=]
	const function check(token: syntax.CstToken<string>): ()
		if
			not is_snake_case(token.text)
			and not is_screaming_snake_case(token.text)
		then
			report(token)
		end
	end

	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitLocal = function(binding: syntax.CstLocal): boolean
		if checked_bindings[binding] then
			return true
		end
		checked_bindings[binding] = true
		check(binding.name)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitStatFunction = function(
		statement: syntax.CstStatFunction
	): boolean
		const global = utils.isExprGlobal(statement.name)
		if global ~= nil then
			check(global.name)
			return true
		end

		const member = utils.isExprIndexName(statement.name)
		if member ~= nil then
			check(member.index)
		end

		return true
	end

	visitor.visitBlock(cst, walker)
	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
