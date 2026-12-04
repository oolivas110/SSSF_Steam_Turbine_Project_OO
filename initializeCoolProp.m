
function initializeCoolProp()
% INITIALIZECOOLPROP
% Loads CoolProp from the project's saved Python packages.
% No installation or download is performed.

% Locate the folder containing this MATLAB function.
projectFolder = fileparts(mfilename('fullpath'));

% CoolProp is stored in the project's python_packages folder.
packageFolder = fullfile(projectFolder, ...
    'python_packages');

% Verify that the necessary package files exist.
if ~isfile(fullfile(packageFolder, ...
        'CoolProp', '__init__.py'))

    error(['CoolProp was not found in: ' ...
        packageFolder]);
end

% Add the saved folder to Python's module search path.
pyrun([
    "import sys"
    "import importlib"
    "if package_dir not in sys.path:"
    "    sys.path.insert(0, package_dir)"
    "importlib.invalidate_caches()"
    ], package_dir=string(packageFolder));

% Test whether CoolProp can perform a calculation.
h = coolPropValue( ...
    'H', 'P', 101325, 'T', 300, 'Nitrogen');

if ~isfinite(h)
    error('CoolProp returned an invalid result.');
end

fprintf('CoolProp ready: %.2f J/kg\n', h);

end
