-- ai generated code

const lint_types = require(`@lint`)
const path = require(`@std/path`)
const syntax = require(`@std/syntax`)
const visitor = require(`@std/syntax/visitor`)

const name = `type_identifier_casing`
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
const function is_pascal_case(identifier: string): boolean
	return string.match(identifier, `^_?[A-Z][A-Za-z0-9]*$`) ~= nil
end

--[=[
	ai generated implementation
]=]
const function is_type_case(identifier: string): boolean
	return is_snake_case(identifier) or is_pascal_case(identifier)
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
			message = `Identifier '{token.text}' must use {expected}.`,
			severity = severity,
			sourcepath = sourcepath,
		})
	end

	--[=[
		ai generated implementation
	]=]
	const function check_type(token: syntax.CstToken<string>): ()
		if not is_type_case(token.text) then
			report(token, `PascalCase or snake_case`)
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function check_value(token: syntax.CstToken<string>): ()
		if not is_snake_case(token.text) then
			report(token, `snake_case`)
		end
	end

	--[=[
		ai generated implementation
	]=]
	const function check_generics(
		generics: syntax.CstPunctuated<
			syntax.CstGenericType
		>?,
		generic_packs: syntax.CstPunctuated<
			syntax.CstGenericTypePack
		>?
	): ()
		if generics ~= nil then
			for _, generic in generics do
				check_type(generic.name)
			end
		end

		if generic_packs ~= nil then
			for _, generic_pack in generic_packs do
				check_type(generic_pack.name)
			end
		end
	end

	const walker = visitor.create()

	--[=[
		ai generated implementation
	]=]
	walker.visitStatTypeAlias = function(
		statement: syntax.CstStatTypeAlias
	): boolean
		check_type(statement.name)
		check_generics(statement.generics, statement.genericPacks)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitStatTypeFunction = function(
		statement: syntax.CstStatTypeFunction
	): boolean
		check_value(statement.name)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitExprFunction = function(
		expression: syntax.CstExprFunction
	): boolean
		check_generics(expression.generics, expression.genericPacks)
		return true
	end

	--[=[
		ai generated implementation
	]=]
	walker.visitTypeFunction = function(
		function_type: syntax.CstTypeFunction
	): boolean
		check_generics(
			function_type.generics,
			function_type.genericPacks
		)
		for _, parameter in function_type.parameters do
			if parameter.name ~= nil then
				check_value(parameter.name)
			end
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
