-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const visitor = require(`@std/syntax/visitor`)

const name = `no_variable_shadowing`
const severity: lint_types.severity = `warning`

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
	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitLocal = function(binding: syntax.CstLocal): boolean
		if checked_bindings[binding] then
			return true
		end
		checked_bindings[binding] = true

		if binding.name.text ~= `_` and binding.shadows ~= nil then
			table.insert(violations, {
				lintname = name,
				location = binding.name.location,
				message = `Variable '{binding.name.text}' shadows an existing local variable.`,
				severity = severity,
				sourcepath = sourcepath,
			})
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
