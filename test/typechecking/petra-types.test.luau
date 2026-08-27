const check = require(`@ext/utils/check`)
const test = require(`@std/test`)
const test_types = require(`@std/test/types`)
const pp = require(`@ext/utils/pp`)

const opts = {
	virtual_parent = `./`,
}

const function typecheck(code: string)
	return check.code(code, opts)
end

const function errors_equal(
	result: check.CheckResult,
	...: string?
): (boolean, string?)
	const expected = { ... }
	const type_errors = result.type_errors
	const count = #type_errors

	local next_index = 1

	local message = ``
	for idx, type_error in type_errors do
		const actual_reason = type_error.reason
		const expected_reason = expected[next_index]

		if expected_reason == actual_reason then
			next_index += 1
		else
			message ..= `\nunexpected type error ({idx}/{count}, `

			const span = type_error.span
			const begin_line, end_line = span.beginLine, span.endLine

			if begin_line == end_line then
				const begin_column, end_column =
					span.beginColumn, span.endColumn

				message ..= `line {begin_line}, column {begin_column}-{end_column})`
			else
				message ..= `lines {begin_line}-{end_line})`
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

			message ..= `\n`
		end
	end

	if message ~= `` then
		return false, message
	end

	return true, nil
end

const cases: {
	[string]: ((test_types.Asserts) -> ())
		| ((test_types.Asserts) -> nil),
} =
	{}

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

cases[`struct + no traits`] = function(ass: test_types.Asserts)
	const result = typecheck([[
const petra = require(`@src/`)

const NewsArticle = petra.struct() {
	headline = petra.prop<<string>>(),
} {}

const should_type_error = NewsArticle { headline = 123 }
const foo = NewsArticle { headline = "testing" }

const bar: string = foo.headline
]])

	ass.that(
		errors_equal(
			result,
			`Expected this to be 'string', but got 'number'`
		)
	)
end

cases[`struct + 2 traits`] = function(ass: test_types.Asserts)
	const result = typecheck([[
const petra = require(`@src/`)

const A = petra.trait(`A`, function(impl)
	impl.erroneous = function(self: petra.This): number
		return ``
	end
	impl.correct = function(self: petra.This): string
		return ``
	end
end)

const B = petra.trait(`B`, function(impl, t)
	impl.erroneous2 = function(self: petra.This): number
		return ``
	end
	impl.correct2 = function(self: petra.This): string
		return ``
	end
end)

const NewsArticle = petra.struct(A, B) {
	headline = petra.prop<<string>>(),
} {}

const instance = NewsArticle({
	headline = "testing",
})

const foo: string = instance.headline
const bar: number = instance:erroneous()
const bax: string = instance:correct()
const baz: number = instance:erroneous2()
const ban: string = instance:correct2()
]])

	ass.that(
		errors_equal(
			result,
			`Expected this to be 'number', but got 'string'`,
			`Expected this to be 'number', but got 'string'`
		)
	)
end

cases[`struct + 1 trait with supertrait`] = function(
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
			`Expected this to be 'number', but got 'string'; the 1st entry in the type pack is \`string\` in the latter type and \`number\` in the former type, and \`string\` is not a subtype of \`number\``
		)
	)
end

cases[`struct + 2 traits with same supertrait`] = function(
	ass: test_types.Asserts
): nil
	const result = typecheck([[
const petra = require(`@src/`)

const Converged = petra.trait(`Converged`, function(impl)
	const methods = petra.methods(impl)

	impl.get_name = petra.fn<<(petra.This) -> string>>()
	impl.defaulted = function(self: petra.This): string
		return methods.get_name(self)
	end
end)

const A = petra.trait(`A`, function(impl, t)
	const converged = Converged.super(t)

	impl.A = function(self: petra.This): string
		return converged.get_name(self)
	end
end)

const B = petra.trait(`B`, function(impl, t)
	const converged = Converged.super(t)

	impl.B = function(self: petra.This): string
		return converged.get_name(self)
	end
end)

const Invalid = petra.struct (A, B) {} {}

const Valid = petra.struct (A, B) {
	headline = petra.prop<<string>>(),
} {
	Converged = {
		get_name = function(self)
			return self.headline
		end,
	},
}

const instance = Valid {
	headline = "testing",
}

const foo: string = instance.headline
const bar: string = instance:get_name()
const baz: string = instance:defaulted()
const quack: string = instance:A()
const goose: string = instance:B()
]])

	const type_errors = result.type_errors

	const first = table.remove(type_errors, 1)
	if not first then
		ass.that(false, `expected one type error to exist`)
		return nil
	end

	ass.strContains(first.reason, `missing field 'Converged'`)

	ass.that(errors_equal(result, nil))
	return nil
end

cases[`struct + 2 traits with colliding method`] = function(
	ass: test_types.Asserts
)
	const result = typecheck([[
const petra = require(`@src/`)

const A = petra.trait(`A`, function(impl)
	impl.collision = function(self: petra.This): string
		return ``
	end
	impl.A = function(self: petra.This): string
		return ``
	end
end)

const B = petra.trait(`B`, function(impl, t)
	impl.collision = function(self: petra.This): string
		return ``
	end
	impl.B = function(self: petra.This): string
		return ``
	end
end)

const NewsArticle = petra.struct(A, B) {} {}

const instance = NewsArticle({})

-- we want this to fail
const bar: string = instance:collision()

-- we want these two to fail, intended syntax is instance.As<Trait>.collision(instance)
const bur: string = instance.AsA:collision()
const sar: string = instance.AsB:collision()

const meow: string = instance.AsA.collision(instance)
const mrrp: string = instance.AsB.collision(instance)

const bax: string = instance:A()
const ban: string = instance:B()
]])
	const type_errors = result.type_errors

	const first, second, third =
		table.remove(type_errors, 1),
		table.remove(type_errors, 1),
		table.remove(type_errors, 1)

	if not (first and second and third) then
		ass.that(
			false,
			`expected three type errors to exist, got {#type_errors}`
		)

		return nil
	end

	ass.strContains(first.reason, `Key 'collision' not found`)
	ass.strContains(second.reason, `Expected this to be 't1 where t1`)
	ass.strContains(third.reason, `Expected this to be 't1 where t1`)

	ass.that(errors_equal(result, nil))
	return nil
end

cases[`Trait.is`] = function(ass: test_types.Asserts): nil
	const result = typecheck([[
const petra = require(`@src/`)

type function no(ty: type)
	return types.negationof(ty)
end

const A = petra.trait(`A`, function(impl)
	impl.A = function(self: petra.This): string
		return ``
	end
end)

const object: unknown = ...

const a_object = A.is(object)

-- we want this to fail because the return is not guaranteed
local nonnil: no<nil> = a_object

assert(a_object)

-- we want this to fail because methods must be fully qualified
const foo = a_object.A

-- we want this to succeed
const bar = a_object.AsA.A(a_object)
]])

	const type_errors = result.type_errors
	const count = #type_errors

	const first = table.remove(type_errors, 1)

	if not first then
		ass.that(false, `expected two type errors to exist, got none`)
		return nil
	end

	ass.strContains(first.reason, `Expected this to be '~nil'`)

	ass.that(
		errors_equal(
			result,
			`Type 't1 & ~(false?) where t1 = \{ read AsA: \{ read A: (t1, ...any) -> string } }' does not have key 'A'`
		)
	)
	return nil
end

cases[`Squash SerDes adapter`] = function(ass: test_types.Asserts)
	const result = typecheck([[
const petra = require(`@src/`)

type Cursor = { buffer }
const NumberSerDes = {
	ser = function(_: Cursor, _: number): () end,
	des = function(_: Cursor): number
		return 0
	end,
}
const Number = petra.squash(NumberSerDes)
const Value = petra.struct()({ value = Number })({})

const instance = Value({ value = 1 })
const value: number = instance.value
instance.value = 2
instance.value = `not a number`
]])

	ass.that(
		errors_equal(
			result,
			`Expected this to be 'number', but got 'string'`
		)
	)
end

test.suite(`typechecking`, function(suite)
	for name, fn in cases do
		suite:case(name, function(asserts)
			(fn :: any)(asserts)
		end)
	end
end)
