-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)

const name = `member_identifier_casing`
const severity: lint_types.severity = `warning`

type CstTable = { [string]: unknown }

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
const function is_pascal_case(identifier: string): boolean
	return string.match(identifier, `^[A-Z][A-Za-z0-9]*$`) ~= nil
end

--[=[
	ai generated implementation
]=]
const function is_upper_snake_case(identifier: string): boolean
	return string.upper(identifier) == identifier
		and string.match(identifier, `^_*[A-Z][A-Z0-9_]*$`) ~= nil
end

--[=[
	ai generated implementation
]=]
const function is_member_case(identifier: string): boolean
	return is_snake_case(identifier)
		or is_pascal_case(identifier)
		or is_upper_snake_case(identifier)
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

	--[=[
		ai generated implementation
	]=]
	const function report(
		token: syntax.CstToken<string>,
		expected: string
	): ()
		table.insert(violations, {
			lintname = name,
			location = token.location,
			message = `Member '{token.text}' must use {expected}.`,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	--[=[
		ai generated implementation
	]=]
	const function check_member(token: syntax.CstToken<string>): ()
		if not is_member_case(token.text) then
			report(
				token,
				`snake_case, PascalCase, or UPPER_SNAKE_CASE`
			)
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function check_type_tables(
		value: unknown,
		seen: { [CstTable]: true? }
	): ()
		if typeof(value) ~= `table` then
			return
		end

		const object = value :: CstTable
		if seen[object] then
			return
		end
		seen[object] = true
		if
			object.tag == `table`
			and typeof(object.entries) == `table`
		then
			const entries =
				object.entries :: { syntax.CstTableTypeItem }
			for _, item in entries do
				if
					object.kind == `type`
					and item.kind == `property`
					and item.indexerOpen == nil
				then
					if not is_snake_case(item.key.text) then
						report(item.key, `snake_case`)
					end
				elseif
					object.kind == `expr`
					and item.kind == `record`
				then
					check_member(item.key)
				end
			end
		end

		for _, child in object do
			check_type_tables(child, seen)
		end
	end

	check_type_tables(cst, {})
	return violations
end

const rule: lint_types.LintRule = {
	name = name,
	lint = lint,
}

return table.freeze(rule)
