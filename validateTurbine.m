
function v = validateTurbine(inputs,results)
% VALIDATETURBINE Engineering consistency validation.

h1 = results.inlet.h;
h2 = results.outlet.h;
h2s = results.idealOutlet.h;

mdot = inputs.mdot;

% Mass balance
v.massResidual = ...
    results.massIn - results.massOut;

% First-law energy balance, Qdot = 0
v.energyResidual = ...
    mdot*h1 - mdot*h2 - results.power;

% Efficiency consistency
etaCalc = (h1-h2)/(h1-h2s);

v.efficiencyResidual = etaCalc-inputs.eta;

% Entropy generation for adiabatic turbine
v.entropyGeneration = ...
    mdot*(results.outlet.s-results.inlet.s);

% Tolerances
massTol = 1e-8*max(1,mdot);

energyScale = max([1,abs(mdot*h1), ...
    abs(mdot*h2),abs(results.power)]);

energyTol = 1e-8*energyScale;

% Individual checks
v.massValid = ...
    abs(v.massResidual) <= massTol;

v.energyValid = ...
    abs(v.energyResidual) <= energyTol;

v.efficiencyValid = ...
    abs(v.efficiencyResidual) <= 1e-7;

v.entropyValid = ...
    v.entropyGeneration >= -1e-6;

v.powerValid = ...
    results.power > 0 && ...
    results.power <= results.idealPower*(1+1e-8);

% Overall result
v.passed = v.massValid && ...
    v.energyValid && ...
    v.efficiencyValid && ...
    v.entropyValid && ...
    v.powerValid;

end
