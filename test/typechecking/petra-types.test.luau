const check = require(`@ext/utils/check`)
const test = require(`@std/test`)
const test_types = require(`@std/test/types`)
const pp = require(`@ext/utils/pp`)

const opts = {
	virtual_parent = `./`,
}

const function stringify_type_errors(
	result: check.CheckResult
): string?
	local found_any = false
	local output = ``

	for _, type_error in result.type_errors do
		found_any = true
		output ..= `{type_error.reason}\n`
	end

	if found_any then
		return output
	end

	return nil
end

const function typecheck(code: string)
	return check.code(code, opts)
end

const function sanitize_str(str: string): string
	const scary_as_spaces = string.gsub(str, `[\r\n\t ]+`, ` `)

	const without_leading_trailing = string.gsub(
		string.gsub(scary_as_spaces, `^%s`, ``),
		`%s$`,
		``
	)

	return without_leading_trailing
end

const function errors_equal(
	result: check.CheckResult,
	...: string?
): (boolean, string?)
	const expected = { ... }
	const type_errors = result.type_errors

	local next_index = 1
	local unexpected_count = 0

	local message = ``
	for _, type_error in type_errors do
		const actual_reason = sanitize_str(type_error.reason)
		local expected_reason = expected[next_index]
		if expected_reason then
			expected_reason = sanitize_str(expected_reason)
		end

		if expected_reason == actual_reason then
			next_index += 1
		else
			unexpected_count += 1
			message ..= `\nunexpected type error {unexpected_count} `

			const span = type_error.span
			const begin_line, end_line = span.beginLine, span.endLine

			if begin_line == end_line then
				const begin_column, end_column =
					span.beginColumn, span.endColumn

				message ..= `(line {begin_line}, column {begin_column}-{end_column})`
			else
				message ..= `(lines {begin_line}-{end_line})`
			end

			if expected_reason == nil then
				message ..= ` - expected no error, but got:`
			else
				message ..= ` - reason was:`
			end
			message ..= `\n{pp.indent(actual_reason)}`

			if expected_reason then
				-- message ..= `\n(byte pattern {table.concat(
				-- { string.byte(actual_reason, 1, #actual_reason) },
				-- `, `
				-- )})`

				message ..= `\nbut we expected:\n{pp.indent(
					expected_reason
				)}`
				-- message ..= `\n(byte pattern {table.concat({
				-- string.byte(expected_reason, 1, #expected_reason),
				-- }, `, `)})`
			end
		end
	end

	if unexpected_count == 0 then
		return true, nil
	end

	return false, message
end

const cases: { [string]: (test_types.Asserts) -> () } = {}

cases[`require @src/ typechecks`] = function(ass: test_types.Asserts)
	const check_result = typecheck([[
	const petra = require(`@src/`)
	]])

	ass.that(errors_equal(check_result, nil))
end

cases[`empty trait declarations`] = function(ass: test_types.Asserts)
	const empty_parameters = typecheck([[
const petra = require(`@src/`)

petra.trait(`A`, function()
end)
]])

	ass.that(errors_equal(empty_parameters, nil))

	const single_parameter = typecheck([[
const petra = require(`@src/`)

petra.trait(`A`, function(impl)
end)
]])

	ass.that(errors_equal(single_parameter, nil))

	const two_parameters = typecheck([[
const petra = require(`@src/`)

petra.trait(`A`, function(impl, t)
end)
]])

	ass.that(errors_equal(two_parameters, nil))
end

cases[`struct with no traits`] = function(ass: test_types.Asserts)
	const result = typecheck([[
const NewsArticle = petra.struct(Summary)({
	headline = petra.prop<<string>>(),
})({})
]])
end

cases[`simple trait / struct usage`] = function(
	ass: test_types.Asserts
)
	const result = typecheck([[
const petra = require(`@src/`)

const Named = petra.trait(`Named`, function(impl)
	const methods = petra.methods(impl)

	impl.get_name = petra.fn<<(petra.This) -> string>>()

	impl.erroneous = function(self: petra.This): number
		return methods.get_name(self)
	end

	impl.correct = function(self: petra.This): string
		return methods.get_name(self)
	end
end)

const Summary = petra.trait(`Summary`, function(impl, t)
	const named = Named.super(t)

	impl.summarize = function(self: petra.This): string
		return named.get_name(self)
	end
end)

const NewsArticle = petra.struct(Summary)({
	headline = petra.prop<<string>>(),
})({
	Named = {
		get_name = function(self)
			return self.headline
		end,
	},
})

const instance = NewsArticle({
	headline = "testing",
})

const foo: string = instance.headline
const bar: string = instance:get_name()
const bax: string = instance:correct()
const baz: number = instance:erroneous()
]])

	ass.that(
		errors_equal(
			result,
			`Expected this to be 'number', but got 'string';`
		)
	)
end

test.suite(`typechecking`, function(suite)
	for name, fn in cases do
		suite:case(name, fn)
	end
end)
