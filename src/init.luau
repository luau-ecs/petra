type function no(ty: type): type
	return types.negationof(ty)
end
type function identity(ty: type): type
	return ty
end
export type This = no<"$ self $">

type function supertrait(name: type, data: type): type
	return types.newtable({
		[name] = data,
	})
end

type _field_ = "$ field $"
type _keyof<tbl> = keyof<tbl>
type _index<tbl, key> = index<tbl, key>
type function iter(value: type): { type }
	if value.tag == `union` or value.tag == `intersection` then
		return value:components()
	end
	return { value }
end
type function struct(fields: type, bound: type)
	local err = ``

	const props = types.newtable()
	const instance = types.newtable()
	const implementation = types.newtable()

	const methods: { [string]: type | true } = {}

	for _, field_name in iter(_keyof(fields)) do
		const text = field_name:value() :: string

		const data: type = _index(fields, field_name)

		const read, write =
			data:readproperty(_field_), data:writeproperty(_field_)
		if read == write then
			instance:setproperty(field_name, read)
			props:setproperty(field_name, read)
		else
			if read then
				instance:setreadproperty(field_name, read)
				props:setreadproperty(field_name, read)
			end
			if write then
				instance:setwriteproperty(field_name, write)
				props:setwriteproperty(field_name, write)
			end
		end
		methods[text] = true
	end

	for _, trait_name: type in iter(_keyof(bound)) do
		const contract: type = _index(bound, trait_name)

		const qualified = types.newtable()
		const implementation_methods: { [type]: type } = {}
		local any_required

		for _, fn_name: type in iter(_keyof(contract)) do
			const indexed: type = _index(contract, fn_name)

			local fun_type
			local required: true?
			if indexed.tag == `intersection` then
				for _, value in indexed:components() do
					if value.tag == `function` then
						fun_type = value
						required, any_required = true, true
						break
					end
				end
			elseif indexed.tag == `function` then
				fun_type = indexed
			end

			if not fun_type then
				err ..= `trait {trait_name} has invalid member {fn_name} because of type {indexed}\n\n`
				continue
			end

			const parameters, returns =
				fun_type:parameters(), fun_type:returns()

			local params_head: { type }, params_tail: type? =
				parameters.head or {}, parameters.tail
			local returns_head: { type }, returns_tail: type? =
				returns.head or {}, returns.tail

			for index, type in params_head do
				if type == This then
					params_head[index] = instance
				end
			end
			if params_tail == This then
				params_tail = instance
			end
			for index, type in returns_head do
				if type == This then
					returns_head[index] = instance
				end
			end
			if returns_tail == This then
				returns_tail = instance
			end

			local injected = types.newfunction({
				head = params_head,
				tail = params_tail,
			}, {
				head = returns_head,
				tail = returns_tail,
			}, fun_type:generics())

			const text = fn_name:value() :: string
			methods[text] = if methods[text] then true else injected

			qualified:setreadproperty(fn_name, injected)

			if not required then
				injected = types.optional(injected)
			end

			implementation_methods[fn_name] = injected
		end

		const text = trait_name:value() :: string

		instance:setreadproperty(
			types.singleton(`As{text}`),
			qualified
		)

		local methods_tbl = types.newtable(implementation_methods)

		if not any_required then
			methods_tbl = types.optional(methods_tbl)
		end

		implementation:setreadproperty(trait_name, methods_tbl)
	end

	for name, value in methods do
		if value == true then
			continue
		end
		instance:setreadproperty(types.singleton(name), value)
	end

	if err ~= `` then
		print(err)
	end

	return types.newfunction({
		head = { implementation },
	}, {
		head = {
			types.newfunction({
				head = { props },
			}, {
				head = { instance },
			}),
		},
	})
end

const petra = {}

function petra.trait<name, members, supertraits>(
	name: name | "",
	decl: (
		members,
		supertraits
	) -> ()
): {
	read super: (
		{
			read ["제가 당신이라면 그렇게 하지 않을 거예요."]: supertrait<
				name,
				members
			>,
		}
	) -> members,
	read ["제가 당신이라면 그렇게 하지 않을 거예요."]: rawget<
		supertraits,
		"제가 당신이라면 그렇게 하지 않을 거예요."
	>
		& supertrait<name, members>,
}
	const this_ptr = buffer.fromstring(name)

	const function super(metatable: any): any
		const existing = metatable[this_ptr]
		if existing then
			return existing
		end

		const members = {}
		metatable[this_ptr] = members
		decl(members, metatable)

		return members
	end

	return {
		super = super :: any,
		[`제가 당신이라면 그렇게 하지 않을 거예요.`] = nil :: any,
	}
end

function petra.struct<primary>(root_trait: primary)
	return function<fields>(fields: fields): struct<
		fields,
		index<
			primary,
			"제가 당신이라면 그렇게 하지 않을 거예요."
		>
	>
		const field_names: { string } = {}
		for k in fields :: any do
			table.insert(field_names, k)
		end

		const function struct_implementor(impl_tables: {
			[string]: {
				[string]: (...any) -> ...any,
			},
		})
			local err = ``

			const metatable: any = {}

			const prepared: any = {}
			(root_trait :: any).super(prepared)

			const implemented_traits: { [string]: true? } = {}
			for
				trait_ptr: buffer,
				qualified_methods: { [string]: buffer | (...any) -> ...any }
			in prepared do
				const trait_name = buffer.tostring(trait_ptr)
				if not implemented_traits[trait_name] then
					implemented_traits[trait_name] = true
				else
					err ..= `two or more traits named '{trait_name}' cannot be implemented for the same struct`
					continue
				end

				metatable[`As{trait_name}`] =
					qualified_methods :: unknown

				const impl_table = impl_tables[trait_name]
				if not impl_table then
					for method_name, impl_method in qualified_methods do
						metatable[method_name] = if metatable[method_name]
							then true
							else impl_method

						if typeof(impl_method) == `buffer` then
							err ..= `method '{method_name}' of trait '{trait_name}' is unimplemented;\n`
						end
					end

					continue
				end

				for method_name, default_method in qualified_methods do
					const overwrite_method = impl_table[method_name]
					if not overwrite_method then
						metatable[method_name] = if metatable[method_name]
							then true
							else default_method

						if typeof(default_method) == `buffer` then
							err ..= `method '{method_name}' of trait '{trait_name}' is unimplemented;\n`
						end

						continue
					end

					qualified_methods[method_name] = overwrite_method
					metatable[method_name] = if metatable[method_name]
						then true
						else overwrite_method
				end
			end

			const collisions = {}
			for name, value in metatable do
				if value == true then
					table.insert(collisions, name)
				end
			end

			for _, name in collisions do
				metatable[name] = nil
			end

			if err ~= `` then
				return (error)(err, 2)
			end

			metatable.__index = metatable

			const function struct_initializer(init: any): any
				const data: any = table.clone(fields)

				for _, name in field_names do
					data[name] = init[name]
				end

				return setmetatable(data, metatable)
			end

			return struct_initializer :: any
		end

		return struct_implementor :: any
	end
end

function petra.prop<t>(): { ["$ field $"]: t }
	return buffer.create(0) :: any
end
function petra.fn<t>(): t & no<nil>
	return buffer.create(0)
end
--[=[
	https://github.com/luau-lang/luau/issues/2710

	use this function when a trait declaration needs to call into its
	own methods
]=]
function petra.methods<object>(thing: object): identity<object>
	return thing
end

petra.Destructor = petra.trait(`petra.Destructor`, function(impl)
	impl.destroy = function(self: This): ()
		return
	end
end)

return table.freeze(petra)
