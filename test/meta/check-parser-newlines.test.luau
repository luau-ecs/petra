-- ai generated code
const check_parser = require(`@ext/utils/check/lute_check_parser`)
const test = require(`@std/test`)
const test_types = require(`@std/test/types`)

type Asserts = test_types.Asserts

--[=[
	ai generated implementation
]=]
const function parses_multiline_diagnostic_reasons(
	asserts: Asserts
): ()
	const result = check_parser.parse([=[
./example.luau:4:7-12: (W0) TypeError: Expected this to be
	'ExpectedType'
but got
	'ActualType'

./example.luau:9:2: (E1) UnknownSymbol: Unknown global 'missing'
]=])

	asserts.eq(#result.type_errors, 1)
	asserts.eq(
		result.type_errors[1].reason,
		`Expected this to be 'ExpectedType' but got 'ActualType'`
	)
	asserts.eq(#result.lint_errors, 1)
	asserts.eq(
		result.lint_errors[1].reason,
		`Unknown global 'missing'`
	)
end

--[=[
	ai generated implementation
]=]
const function parses_windows_newlines(asserts: Asserts): ()
	const result = check_parser.parse(
		`C:\\example.luau:2:3-4: (W0) TypeError: First line\r\nsecond line\r\n`
	)

	asserts.eq(#result.type_errors, 1)
	asserts.eq(result.type_errors[1].reason, `First line second line`)
	asserts.eq(result.type_errors[1].source_path, `C:\\example.luau`)
end

test.suite(`check parser`, function(suite)
	suite:case(
		`parses multiline diagnostic reasons`,
		parses_multiline_diagnostic_reasons
	)
	suite:case(`parses Windows newlines`, parses_windows_newlines)
end)
