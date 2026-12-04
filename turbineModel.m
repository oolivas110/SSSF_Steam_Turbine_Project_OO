
function results = turbineModel(inputs)
% TURBINEMODEL Steady-state, adiabatic turbine model.
%
% Required inputs:
% P1    MPa
% T1    Celsius
% P2    MPa
% mdot  kg/s
% eta   decimal fraction (0 to 1)
% fluid working-fluid name

checkTurbineInputs(inputs);

% Inlet thermodynamic state
state1 = fluidProperties( ...
    inputs.fluid,'PT',inputs.P1,inputs.T1);


% Identify the requested expansion system.
if strcmp(inputs.fluid,'Liquid Water')

    % Hydraulic expansion: require liquid inlet.
    if ~strcmpi(state1.phase,'Compressed liquid')
        error(['Liquid Water mode requires a ' ...
            'compressed-liquid inlet state.']);
    end

else
    % Steam/gas expansion: reject liquid inlet.
    inletPhase = lower(state1.phase);

    if contains(inletPhase,'liquid') || ...
            strcmp(inletPhase,'saturated mixture')
        error('Turbine inlet must be vapor or gas.');
    end

    if isfinite(state1.x) && state1.x < 1-1e-6
        error('Wet inlet mixture is not allowed.');
    end
end


% Isentropic outlet state: s2s = s1
state2s = fluidProperties( ...
    inputs.fluid,'PS',inputs.P2,state1.s);

% Ideal specific turbine work
wIdeal = state1.h - state2s.h;

if wIdeal <= 0
    error('No positive isentropic work is available.');
end

% Actual outlet enthalpy
h2 = state1.h - inputs.eta*wIdeal;

% Actual outlet state
state2 = fluidProperties( ...
    inputs.fluid,'PH',inputs.P2,h2);

% Ensure liquid-water expansion stays liquid-only.
if strcmp(inputs.fluid,'Liquid Water')
    if ~strcmpi(state2.phase,'Compressed liquid')
        error(['Liquid expansion has reached a ' ...
            'non-liquid outlet state.']);
    end
end

% Turbine calculations
wActual = state1.h - state2.h;
Wdot = inputs.mdot * wActual;

% Output structure
results.fluid = inputs.fluid;
results.inlet = state1;
results.idealOutlet = state2s;
results.outlet = state2;

results.idealSpecificWork = wIdeal;
results.specificWork = wActual;

results.power = Wdot;                % kW
results.idealPower = inputs.mdot*wIdeal;
results.efficiency = inputs.eta;

results.massIn = inputs.mdot;
results.massOut = inputs.mdot;

% Outlet moisture information
results.quality = state2.x;

end
