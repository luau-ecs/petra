-- ai generated code
const test = require(`@std/test`)
const test_types = require(`@std/test/types`)
const petra = require(`@src/`)

type Asserts = test_types.Asserts
type TestSuite = test_types.TestSuite
type This = petra.This
type RuntimeStruct = (unknown) -> (unknown) -> (unknown) -> unknown

const runtime_struct = (petra.struct :: unknown) :: RuntimeStruct

--[=[
	ai generated implementation
]=]
const function expect_error(
	asserts: Asserts,
	message: string,
	action: () -> ()
): ()
	const success, failure = pcall(action)
	asserts.eq(success, false)
	asserts.strContains(tostring(failure), message)
end

--[=[
	ai generated implementation
]=]
const function module_is_frozen(asserts: Asserts): ()
	asserts.eq(table.isfrozen(petra), true)
	--[=[
		ai generated implementation
	]=]
	expect_error(asserts, `readonly table`, function(): ()
		((petra :: unknown) :: { Added: boolean }).Added = true
	end)
end

--[=[
	ai generated implementation
]=]
const function initializes_and_mutates_fields(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Empty = petra.trait(`FieldsEmpty`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.noop = function(_: This): () end
	end)
	const Record = petra.struct(Empty)({
		count = petra.prop<<number>>(),
		label = petra.prop<<string>>(),
	})({})
	const value = Record({ count = 3, label = `before` })

	const initial_count: number = value.count
	const initial_label: string = value.label
	asserts.eq(initial_count, 3)
	asserts.eq(initial_label, `before`)

	value.count = 8
	value.label = `after`
	asserts.eq(value.count, 8)
	asserts.eq(value.label, `after`)
end

--[=[
	ai generated implementation
]=]
const function keeps_instance_fields_independent(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Empty = petra.trait(`IndependentEmpty`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.noop = function(_: This): () end
	end)
	const Counter = petra.struct(Empty)({
		count = petra.prop<<number>>(),
	})({})
	const first = Counter({ count = 1 })
	const second = Counter({ count = 2 })

	first.count = 10
	asserts.eq(first.count, 10)
	asserts.eq(second.count, 2)
	asserts.neq(first, second)
end

--[=[
	ai generated implementation
]=]
const function installs_default_without_implementation_table(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Named = petra.trait(`DefaultOnly`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.name = function(_: This): string
			return `default`
		end
	end)
	const Value =
		petra.struct(Named)({ marker = petra.prop<<boolean>>() })({})
	const value = Value({ marker = true })

	const name: string = value:name()
	asserts.eq(name, `default`)
end

--[=[
	ai generated implementation
]=]
const function installs_default_with_empty_implementation_table(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Named = petra.trait(`ExplicitEmpty`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.name = function(_: This): string
			return `default`
		end
	end)
	const Value =
		petra.struct(Named)({ marker = petra.prop<<boolean>>() })({
			ExplicitEmpty = {},
		})

	asserts.eq(Value({ marker = true }):name(), `default`)
end

--[=[
	ai generated implementation
]=]
const function implements_required_method(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Named = petra.trait(`RequiredNamed`, function(impl): ()
		impl.name = petra.fn<<(This) -> string>>()
	end)
	const Value = petra.struct(Named)({
		label = petra.prop<<string>>(),
	})({
		RequiredNamed = {
			--[=[
				ai generated implementation
			]=]
			name = function(self): string
				return self.label
			end,
		},
	})
	const value = Value({ label = `implemented` })

	const name: string = value:name()
	asserts.eq(name, `implemented`)
end

--[=[
	ai generated implementation
]=]
const function rejects_missing_required_method(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Required = petra.trait(`MissingRequired`, function(impl): ()
		impl.run = petra.fn<<(This) -> string>>()
	end)

	--[=[
		ai generated implementation
	]=]
	expect_error(
		asserts,
		`method 'run' of trait 'MissingRequired' is unimplemented`,
		function(): ()
			runtime_struct(Required)({})({})
		end
	)
end

--[=[
	ai generated implementation
]=]
const function reports_every_missing_required_method(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Required = petra.trait(`ManyRequired`, function(impl): ()
		impl.first = petra.fn<<(This) -> string>>()
		impl.second = petra.fn<<(This) -> number>>()
	end)
	--[=[
		ai generated implementation
	]=]
	const success, failure = pcall(function(): ()
		runtime_struct(Required)({})({})
	end)

	asserts.eq(success, false)
	asserts.strContains(
		tostring(failure),
		`method 'first' of trait 'ManyRequired' is unimplemented`
	)
	asserts.strContains(
		tostring(failure),
		`method 'second' of trait 'ManyRequired' is unimplemented`
	)
end

--[=[
	ai generated implementation
]=]
const function inherited_default_calls_required_supertrait_method(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Named = petra.trait(`InheritedNamed`, function(impl): ()
		impl.name = petra.fn<<(This) -> string>>()
	end)
	--[=[
		ai generated implementation
	]=]
	const Summary = petra.trait(
		`InheritedSummary`,
		function(impl, traits): ()
			const named = Named.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.summary = function(self: This): string
				return `summary: {named.name(self)}`
			end
		end
	)
	const Article = petra.struct(Summary)({
		headline = petra.prop<<string>>(),
	})({
		InheritedNamed = {
			--[=[
				ai generated implementation
			]=]
			name = function(self): string
				return self.headline
			end,
		},
	})
	const article = Article({ headline = `working` })

	const summary: string = article:summary()
	asserts.eq(summary, `summary: working`)
	asserts.eq(article:name(), `working`)
end

--[=[
	ai generated implementation
]=]
const function overrides_default_method(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Greeter = petra.trait(
		`OverriddenGreeter`,
		function(impl): ()
			--[=[
			ai generated implementation
		]=]
			impl.greet = function(_: This, name: string): string
				return `hello {name}`
			end
		end
	)
	const Value =
		petra.struct(Greeter)({ marker = petra.prop<<boolean>>() })({
			OverriddenGreeter = {
				--[=[
				ai generated implementation
			]=]
				greet = function(_, name: string): string
					return `welcome {name}`
				end,
			},
		})
	const value = Value({ marker = true })

	asserts.eq(value:greet(`reader`), `welcome reader`)
	asserts.eq(
		value.AsOverriddenGreeter.greet(value, `reader`),
		`welcome reader`
	)
end

--[=[
	ai generated implementation
]=]
const function composes_multiple_inheritance_levels(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Base = petra.trait(`MultiBase`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.base = function(_: This): string
			return `base`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Middle = petra.trait(
		`MultiMiddle`,
		function(impl, traits): ()
			const base = Base.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.middle = function(self: This): string
				return `{base.base(self)}-middle`
			end
		end
	)
	--[=[
		ai generated implementation
	]=]
	const Top = petra.trait(`MultiTop`, function(impl, traits): ()
		const middle = Middle.super(traits)
		--[=[
			ai generated implementation
		]=]
		impl.top = function(self: This): string
			return `{middle.middle(self)}-top`
		end
	end)
	const Value =
		petra.struct(Top)({ marker = petra.prop<<boolean>>() })({})
	const value = Value({ marker = true })

	const base = ((value :: unknown) :: { base: (unknown) -> string }).base
	asserts.eq(base(value), `base`)
	asserts.eq(value:middle(), `base-middle`)
	asserts.eq(value:top(), `base-middle-top`)
end

--[=[
	ai generated implementation
]=]
const function initializes_diamond_supertrait_once(
	asserts: Asserts
): ()
	local base_declarations = 0
	--[=[
		ai generated implementation
	]=]
	const Base = petra.trait(`DiamondBase`, function(impl): ()
		base_declarations += 1
		--[=[
			ai generated implementation
		]=]
		impl.value = function(_: This): number
			return 7
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Left = petra.trait(`DiamondLeft`, function(impl, traits): ()
		Base.super(traits)
		--[=[
			ai generated implementation
		]=]
		impl.left = function(_: This): string
			return `left`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Right = petra.trait(
		`DiamondRight`,
		function(impl, traits): ()
			Base.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.right = function(_: This): string
				return `right`
			end
		end
	)
	--[=[
		ai generated implementation
	]=]
	const Root = petra.trait(`DiamondRoot`, function(impl, traits): ()
		Left.super(traits)
		Right.super(traits)
		--[=[
			ai generated implementation
		]=]
		impl.root = function(_: This): string
			return `root`
		end
	end)
	const Value =
		petra.struct(Root)({ marker = petra.prop<<boolean>>() })({})

	asserts.eq(base_declarations, 1)
	const value = Value({ marker = true })
	const inherited_value = (
		(value :: unknown) :: { value: (unknown) -> number }
	).value
	asserts.eq(inherited_value(value), 7)
end

--[=[
	ai generated implementation
]=]
const function declarations_run_per_struct_not_per_instance(
	asserts: Asserts
): ()
	local declarations = 0
	--[=[
		ai generated implementation
	]=]
	const Counted = petra.trait(
		`CountedDeclaration`,
		function(impl): ()
			declarations += 1
			--[=[
			ai generated implementation
		]=]
			impl.count = function(_: This): number
				return declarations
			end
		end
	)
	const First = petra.struct(Counted)({
		marker = petra.prop<<boolean>>(),
	})({})

	asserts.eq(declarations, 1)
	First({ marker = true })
	First({ marker = false })
	asserts.eq(declarations, 1)

	const Second = petra.struct(Counted)({
		marker = petra.prop<<boolean>>(),
	})({})
	asserts.eq(declarations, 2)
	asserts.eq(Second({ marker = true }):count(), 2)
end

--[=[
	ai generated implementation
]=]
const function qualifies_colliding_trait_methods(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Left = petra.trait(`CollisionLeft`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.side = function(_: This): string
			return `left`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Right = petra.trait(`CollisionRight`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.side = function(_: This): string
			return `right`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Root = petra.trait(
		`CollisionRoot`,
		function(impl, traits): ()
			Left.super(traits)
			Right.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.root = function(_: This): string
				return `root`
			end
		end
	)
	const Value =
		petra.struct(Root)({ marker = petra.prop<<boolean>>() })({
			CollisionLeft = {},
			CollisionRight = {},
		})
	const value = Value({ marker = true })

	asserts.eq(value.AsCollisionLeft.side(value), `left`)
	asserts.eq(value.AsCollisionRight.side(value), `right`)
	asserts.eq(((value :: unknown) :: { side: unknown? }).side, nil)
end

--[=[
	ai generated implementation
]=]
const function qualifies_distinct_trait_methods(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const First = petra.trait(`QualifiedFirst`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.first = function(_: This): number
			return 1
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Second = petra.trait(`QualifiedSecond`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.second = function(_: This): number
			return 2
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Root = petra.trait(
		`QualifiedRoot`,
		function(impl, traits): ()
			First.super(traits)
			Second.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.root = function(_: This): string
				return `root`
			end
		end
	)
	const Value =
		petra.struct(Root)({ marker = petra.prop<<boolean>>() })({})
	const value = Value({ marker = true })

	asserts.eq(value:first(), 1)
	asserts.eq(value:second(), 2)
	asserts.eq(value.AsQualifiedFirst.first(value), 1)
	asserts.eq(value.AsQualifiedSecond.second(value), 2)
end

--[=[
	ai generated implementation
]=]
const function rejects_distinct_traits_with_same_name(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const First = petra.trait(`RepeatedName`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.first = function(_: This): number
			return 1
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Second = petra.trait(`RepeatedName`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.second = function(_: This): number
			return 2
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Root = petra.trait(
		`RepeatedNameRoot`,
		function(_, traits): ()
			First.super(traits)
			Second.super(traits)
		end
	)

	--[=[
		ai generated implementation
	]=]
	expect_error(
		asserts,
		`two or more traits named 'RepeatedName'`,
		function(): ()
			runtime_struct(Root)({})({})
		end
	)
end

--[=[
	ai generated implementation
]=]
const function supports_arguments_and_multiple_returns(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Arithmetic = petra.trait(`Arithmetic`, function(impl): ()
		impl.calculate =
			petra.fn<<(This, number, number) -> (number, number)>>()
	end)
	const Calculator = petra.struct(Arithmetic)({
		offset = petra.prop<<number>>(),
	})({
		Arithmetic = {
			--[=[
				ai generated implementation
			]=]
			calculate = function(
				self,
				left: number,
				right: number
			): (number, number)
				return left + right + self.offset, left * right
			end,
		},
	})
	const calculator = Calculator({ offset = 5 })
	const sum: number, product: number = calculator:calculate(3, 4)

	asserts.eq(sum, 12)
	asserts.eq(product, 12)
end

--[=[
	ai generated implementation
]=]
const function supports_methods_returning_self(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Chain = petra.trait(`Chain`, function(impl): ()
		impl.identity = petra.fn<<(This) -> This>>()
	end)
	const Value = petra.struct(Chain)({
		value = petra.prop<<number>>(),
	})({
		Chain = {
			--[=[
				ai generated implementation
			]=]
			identity = function(self)
				return self
			end,
		},
	})
	const value = Value({ value = 4 })
	const returned = value:identity()

	asserts.eq(returned, value)
	asserts.eq(returned.value, 4)
end

--[=[
	ai generated implementation
]=]
const function fields_shadow_unqualified_methods(asserts: Asserts): ()
	--[=[
		ai generated implementation
	]=]
	const Label = petra.trait(`ShadowedLabel`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.label = function(_: This): string
			return `method`
		end
	end)
	const Value = petra.struct(Label)({
		label = petra.prop<<string>>(),
	})({})
	const value = Value({ label = `field` })
	const runtime_value = (value :: unknown) :: {
		label: string,
		AsShadowedLabel: {
			label: (unknown) -> string,
		},
	}

	const label: string = runtime_value.label
	asserts.eq(label, `field`)
	asserts.eq(
		runtime_value.AsShadowedLabel.label(runtime_value),
		`method`
	)
end

--[=[
	ai generated implementation
]=]
const function trait_is_recognizes_direct_and_inherited_traits(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Base = petra.trait(`IsBase`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.base = function(_: This): string
			return `base`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Derived = petra.trait(
		`IsDerived`,
		function(impl, traits): ()
			Base.super(traits)
			--[=[
			ai generated implementation
		]=]
			impl.derived = function(_: This): string
				return `derived`
			end
		end
	)
	const Value = petra.struct(Derived)({
		marker = petra.prop<<boolean>>(),
	})({})
	const value = Value({ marker = true })

	asserts.eq(Derived.is(value), value)
	asserts.eq(Base.is(value), value)
end

--[=[
	ai generated implementation
]=]
const function trait_is_rejects_values_without_the_trait(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const Expected = petra.trait(`IsExpected`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.shared = function(_: This): string
			return `expected`
		end
	end)
	--[=[
		ai generated implementation
	]=]
	const Other = petra.trait(`IsOther`, function(impl): ()
		--[=[
			ai generated implementation
		]=]
		impl.shared = function(_: This): string
			return `other`
		end
	end)
	const OtherValue = petra.struct(Other)({})({})

	asserts.eq(Expected.is(OtherValue({})), nil)
	asserts.eq(Expected.is({ shared = `field` }), nil)
	asserts.eq(Expected.is(setmetatable({}, {})), nil)
	asserts.eq(Expected.is(false), nil)
	asserts.eq(Expected.is(`value`), nil)
end

--[=[
	ai generated implementation
]=]
const function trait_is_distinguishes_traits_with_the_same_name(
	asserts: Asserts
): ()
	--[=[
		ai generated implementation
	]=]
	const First = petra.trait(`IsRepeated`, function(): ()
		return
	end)
	--[=[
		ai generated implementation
	]=]
	const Second = petra.trait(`IsRepeated`, function(): ()
		return
	end)
	const FirstValue = petra.struct(First)({})({})
	const value = FirstValue({})

	asserts.eq(First.is(value), value)
	asserts.eq(Second.is(value), nil)
end

--[=[
	ai generated implementation
]=]
const function initializes_and_mutates_static_datatype_fields(
	asserts: Asserts
): ()
	const Int32 = petra.datatype({
		kind = `static`,
		debug_name = `int32`,
		bytes = 4,
		--[=[
			ai generated implementation
		]=]
		reader = function(buf: buffer, byte: number): number
			return buffer.readi32(buf, byte)
		end,
		--[=[
			ai generated implementation
		]=]
		writer = function(
			buf: buffer,
			byte: number,
			value: number
		): ()
			buffer.writei32(buf, byte, value)
		end,
	})
	const Pair = petra.struct()({
		left = Int32,
		right = Int32,
	})({})
	const value = Pair({ left = 12, right = 34 })

	asserts.eq(value.left, 12)
	asserts.eq(value.right, 34)

	value.left = -5
	asserts.eq(value.left, -5)
	asserts.eq(value.right, 34)
end

--[=[
	ai generated implementation
]=]
const function keeps_static_datatype_storage_independent(
	asserts: Asserts
): ()
	const Byte = petra.datatype({
		kind = `static`,
		debug_name = `byte`,
		bytes = 1,
		--[=[
			ai generated implementation
		]=]
		reader = function(buf: buffer, byte: number): number
			return buffer.readu8(buf, byte)
		end,
		--[=[
			ai generated implementation
		]=]
		writer = function(
			buf: buffer,
			byte: number,
			value: number
		): ()
			buffer.writeu8(buf, byte, value)
		end,
	})
	const Value = petra.struct()({ byte = Byte })({})
	const first = Value({ byte = 1 })
	const second = Value({ byte = 2 })

	first.byte = 9
	asserts.eq(first.byte, 9)
	asserts.eq(second.byte, 2)
end

--[=[
	ai generated implementation
]=]
const function initializes_and_replaces_dynamic_datatype_buffers(
	asserts: Asserts
): ()
	const Text = petra.datatype({
		kind = `dynamic`,
		debug_name = `text`,
		--[=[
			ai generated implementation
		]=]
		reader = function(buf: buffer): string
			return buffer.tostring(buf)
		end,
		--[=[
			ai generated implementation
		]=]
		writer = function(_: buffer, value: string): buffer
			return buffer.fromstring(value)
		end,
	})
	const Value = petra.struct()({ text = Text })({})
	const value = Value({ text = `short` })

	asserts.eq(value.text, `short`)
	value.text = `a longer replacement`
	asserts.eq(value.text, `a longer replacement`)
end

--[=[
	ai generated implementation
]=]
const function keeps_trait_methods_with_serialized_fields(
	asserts: Asserts
): ()
	const Text = petra.datatype({
		kind = `dynamic`,
		debug_name = `text`,
		--[=[
			ai generated implementation
		]=]
		reader = function(buf: buffer): string
			return buffer.tostring(buf)
		end,
		--[=[
			ai generated implementation
		]=]
		writer = function(_: buffer, value: string): buffer
			return buffer.fromstring(value)
		end,
	})
	--[=[
		ai generated implementation
	]=]
	const Described = petra.trait(
		`SerializedDescribed`,
		function(impl): ()
			--[=[
			ai generated implementation
		]=]
			impl.describe = function(_: This): string
				return `described`
			end
		end
	)
	const Value = petra.struct(Described)({ text = Text })({})
	const value = Value({ text = `contents` })

	asserts.eq(value:describe(), `described`)
	asserts.eq(
		value.AsSerializedDescribed.describe(value),
		`described`
	)
end

--[=[
	ai generated implementation
]=]
const function mixes_props_with_serialized_fields(
	asserts: Asserts
): ()
	const Flag = petra.datatype({
		kind = `static`,
		debug_name = `flag`,
		bytes = 1,
		--[=[
			ai generated implementation
		]=]
		reader = function(buf: buffer, byte: number): boolean
			return buffer.readu8(buf, byte) ~= 0
		end,
		--[=[
			ai generated implementation
		]=]
		writer = function(
			buf: buffer,
			byte: number,
			value: boolean
		): ()
			buffer.writeu8(buf, byte, if value then 1 else 0)
		end,
	})
	const Value = petra.struct()({
		enabled = Flag,
		label = petra.prop<<string>>(),
	})({})
	const value = Value({ enabled = true, label = `before` })

	asserts.eq(value.enabled, true)
	asserts.eq(value.label, `before`)
	value.enabled = false
	value.label = `after`
	asserts.eq(value.enabled, false)
	asserts.eq(value.label, `after`)
end

--[=[
	ai generated implementation
]=]
const function adapts_squash_serdes_to_dynamic_datatypes(
	asserts: Asserts
): ()
	type SquashCursor = { buffer }

	const serdes = {
		--[=[
			ai generated implementation
		]=]
		ser = function(cursor: SquashCursor, value: string): ()
			const size = #value
			const backing = buffer.create(size + 4)
			buffer.writeu32(backing, 0, size + 4)
			buffer.writestring(backing, 4, value)
			cursor[1] = backing
		end,
		--[=[
			ai generated implementation
		]=]
		des = function(cursor: SquashCursor): string
			const backing = cursor[1]
			const position = buffer.readu32(backing, 0)
			const size = position - 4
			buffer.writeu32(backing, 0, 4)

			return buffer.readstring(backing, 4, size)
		end,
	}
	const Text = petra.squash(serdes)
	const Value = petra.struct()({ text = Text })({})
	const first = Value({ text = `short` })
	const second = Value({ text = `independent` })

	asserts.eq(first.text, `short`)
	asserts.eq(second.text, `independent`)

	first.text = `a replacement larger than the initial capacity`
	asserts.eq(
		first.text,
		`a replacement larger than the initial capacity`
	)
	asserts.eq(second.text, `independent`)
end

--[=[
	ai generated implementation
]=]
const function destructor_default_is_available(asserts: Asserts): ()
	const Resource = petra.struct(petra.Destructor)({
		name = petra.prop<<string>>(),
	})({})
	const resource = Resource({ name = `resource` })

	resource:destroy()
	asserts.eq(resource.name, `resource`)
end

--[=[
	ai generated implementation
]=]
const function register_suite(suite: TestSuite): ()
	suite:case(`exports a frozen module`, module_is_frozen)
	suite:case(
		`initializes and mutates typed fields`,
		initializes_and_mutates_fields
	)
	suite:case(
		`keeps instance fields independent`,
		keeps_instance_fields_independent
	)
	suite:case(
		`installs a default without an implementation table`,
		installs_default_without_implementation_table
	)
	suite:case(
		`installs a default with an empty implementation table`,
		installs_default_with_empty_implementation_table
	)
	suite:case(
		`implements a required method`,
		implements_required_method
	)
	suite:case(
		`rejects a missing required method`,
		rejects_missing_required_method
	)
	suite:case(
		`reports every missing required method`,
		reports_every_missing_required_method
	)
	suite:case(
		`lets an inherited default call a required supertrait method`,
		inherited_default_calls_required_supertrait_method
	)
	suite:case(`overrides a default method`, overrides_default_method)
	suite:case(
		`composes multiple inheritance levels`,
		composes_multiple_inheritance_levels
	)
	suite:case(
		`initializes a diamond supertrait once`,
		initializes_diamond_supertrait_once
	)
	suite:case(
		`runs declarations per struct rather than per instance`,
		declarations_run_per_struct_not_per_instance
	)
	suite:case(
		`qualifies colliding trait methods`,
		qualifies_colliding_trait_methods
	)
	suite:case(
		`qualifies distinct trait methods`,
		qualifies_distinct_trait_methods
	)
	suite:case(
		`rejects distinct traits with the same name`,
		rejects_distinct_traits_with_same_name
	)
	suite:case(
		`supports arguments and multiple returns`,
		supports_arguments_and_multiple_returns
	)
	suite:case(
		`supports methods returning self`,
		supports_methods_returning_self
	)
	suite:case(
		`lets fields shadow unqualified methods`,
		fields_shadow_unqualified_methods
	)
	suite:case(
		`recognizes direct and inherited traits with Trait.is`,
		trait_is_recognizes_direct_and_inherited_traits
	)
	suite:case(
		`rejects values without the trait with Trait.is`,
		trait_is_rejects_values_without_the_trait
	)
	suite:case(
		`distinguishes same-named traits with Trait.is`,
		trait_is_distinguishes_traits_with_the_same_name
	)
	suite:case(
		`initializes and mutates static datatype fields`,
		initializes_and_mutates_static_datatype_fields
	)
	suite:case(
		`keeps static datatype storage independent`,
		keeps_static_datatype_storage_independent
	)
	suite:case(
		`initializes and replaces dynamic datatype buffers`,
		initializes_and_replaces_dynamic_datatype_buffers
	)
	suite:case(
		`keeps trait methods available with serialized fields`,
		keeps_trait_methods_with_serialized_fields
	)
	suite:case(
		`mixes props with serialized fields`,
		mixes_props_with_serialized_fields
	)
	suite:case(
		`adapts Squash SerDes to dynamic datatypes`,
		adapts_squash_serdes_to_dynamic_datatypes
	)
	suite:case(
		`provides the default destructor`,
		destructor_default_is_available
	)
end

test.suite(`runtime`, register_suite)
