
function value = coolPropValue(output, key1, val1, ...
    key2, val2, fluid)
% COOLPROPVALUE
% Calls CoolProp through Python using pyrun.
% Automatically adds the user installation directory
% to Python's import search path.

code = [
    "import sys"
    "import site"
    "import importlib"
    ""
    "user_path = site.getusersitepackages()"
    ""
    "if user_path not in sys.path:"
    "    sys.path.insert(0, user_path)"
    ""
    "importlib.invalidate_caches()"
    ""
    "from CoolProp.CoolProp import PropsSI"
    ""
    "result = float(PropsSI(" + ...
    "output, key1, val1, key2, val2, fluid))"
    ];

result = pyrun(code, "result", ...
    output=string(output), ...
    key1=string(key1), ...
    val1=double(val1), ...
    key2=string(key2), ...
    val2=double(val2), ...
    fluid=string(fluid));

value = double(result);

end
