
function setupCoolProp()
% SETUPCOOLPROP
% Check for CoolProp and install it into the
% MATLAB Online user Python environment if absent.

pe = pyenv;
pythonExe = char(pe.Executable);

site = py.importlib.import_module('site');
sys = py.importlib.import_module('sys');

userPath = char(site.getusersitepackages());

% Check whether CoolProp is installed.
packageFolder = fullfile(userPath,'CoolProp');

if ~isfolder(packageFolder)

    fprintf('CoolProp missing. Installing...\n');

    % Download official pip bootstrap script.
    installer = fullfile(tempdir,'get-pip.py');

    websave(installer, ...
        'https://bootstrap.pypa.io/get-pip.py');

    % Install pip if necessary.
    [pipStatus,~] = system( ...
        ['"' pythonExe '" -m pip --version 2>&1']);

    if pipStatus ~= 0

        command = sprintf( ...
            '"%s" "%s" --user 2>&1', ...
            pythonExe,installer);

        [status,output] = system(command);

        disp(output);

        if status ~= 0
            error('Could not install pip.');
        end
    end

    % Install CoolProp and its dependencies.
    command = sprintf( ...
        '"%s" -m pip install --user CoolProp==8.1.0 2>&1', ...
        pythonExe);

    [status,output] = system(command);

    disp(output);

    if status ~= 0
        error('CoolProp installation failed.');
    end
end

% Ensure Python searches user packages.
paths = string(cell(sys.path));

if ~any(strcmp(paths,string(userPath)))
    sys.path.insert(int32(0),userPath);
end

py.importlib.invalidate_caches();

% Verify property calculations through pyrun.
h = coolPropValue( ...
    'H','P',101325,'T',300,'Nitrogen');

fprintf('CoolProp is ready!\n');
fprintf('Nitrogen test: %.2f J/kg\n',h);

end
