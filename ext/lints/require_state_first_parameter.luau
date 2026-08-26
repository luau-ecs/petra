-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const utils = require(`@std/syntax/utils`)
const visitor = require(`@std/syntax/visitor`)

const name = `require_state_first_parameter`
const message =
	`Annotate the first library function parameter as 'State'.`
const severity: lint_types.severity = `warning`

--[=[
	ai generated implementation
]=]
const function is_library_file(sourcepath: path.Path?): boolean
	if sourcepath == nil then
		return false
	end

	const basename = path.basename(sourcepath)
	return basename ~= nil
		and string.match(basename, `lib%.luau$`) ~= nil
end

--[=[
	ai generated implementation
]=]
const function is_state_annotation(
	annotation: syntax.CstType?
): boolean
	if annotation == nil then
		return false
	end

	const reference = utils.isTypeReference(annotation)
	return reference ~= nil
		and reference.prefix == nil
		and reference.name.text == `State`
		and reference.parameters == nil
end

--[=[
	ai generated implementation
]=]
const function lint(
	cst: syntax.CstStatBlock,
	sourcepath: path.Path?,
	_context: lint_types.RuleContext
): { lint_types.LintViolation }
	if not is_library_file(sourcepath) then
		return {}
	end

	const violations: { lint_types.LintViolation } = {}
	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitStatFunction = function(
		statement: syntax.CstStatFunction
	): boolean
		const first_parameter = statement.func.parameters[1]
		if
			first_parameter == nil
			or not is_state_annotation(first_parameter.annotation)
		then
			table.insert(violations, {
				lintname = name,
				location = if first_parameter == nil
					then statement.name.location
					else first_parameter.location,
				message = message,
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
