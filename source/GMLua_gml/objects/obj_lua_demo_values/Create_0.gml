/// Values: a GML struct goes into a Lua function and a new struct comes back.
L = lua_state_create();
lua_run_string(L, @'
function summarize(inv)
  local total, heaviest = 0, nil
  for _, item in ipairs(inv.items) do
    total = total + item.weight * item.count
    if not heaviest or item.weight > heaviest.weight then heaviest = item end
  end
  table.sort(inv.items, function(a, b) return a.name < b.name end)
  local names = {}
  for i, item in ipairs(inv.items) do names[i] = item.name end
  return { owner = inv.owner, total_weight = total, heaviest = heaviest and heaviest.name,
           over_limit = total > inv.limit, sorted_names = names }
end

function identity(...) return ... end
', "values");

inventory = {
    owner: "Hero",
    limit: 40,
    items: [
        { name: "sword",  weight: 6,   count: 1 },
        { name: "potion", weight: 0.5, count: 6 },
        { name: "arrow",  weight: 0.1, count: 40 },
    ],
};
result = undefined;
roundtrip = undefined;
samples = [42, 2.5, "text ✓", true, undefined, [1, [2, [3]]], { a: { b: { c: "deep" } } }, int64(1) << 60];

summarize = function()
{
    result = lua_call(L, "summarize", inventory);
    if (is_undefined(result)) result = lua_demo_error(L);
};
do_roundtrip = function()
{
    lua_call_array(L, "identity", samples);
    roundtrip = lua_get_results(L);
};
summarize();
do_roundtrip();
var _same = true;
for (var _i = 0; _i < array_length(samples); _i++) if (!lua_test_equal(samples[_i], roundtrip[_i])) _same = false;
global.lua_page_report = $"summary={json_stringify(result)} roundtrip_same={_same}";
