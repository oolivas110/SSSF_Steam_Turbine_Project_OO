
function checkTurbineInputs(inputs)
% CHECKTURBINEINPUTS Validate input structure.

required = {'P1','T1','P2','mdot','eta','fluid'};

for k = 1:numel(required)
    if ~isfield(inputs,required{k})
        error('Missing input: %s',required{k});
    end
end

numbers = [inputs.P1,inputs.T1, ...
    inputs.P2,inputs.mdot,inputs.eta];

if any(~isfinite(numbers)) || ~isreal(numbers)
    error('All numerical inputs must be finite and real.');
end

if inputs.P1 <= 0 || inputs.P2 <= 0
    error('Both pressures must be positive.');
end

if inputs.P1 <= inputs.P2
    error('Inlet pressure must exceed outlet pressure.');
end

if inputs.P1 > 20 || inputs.P2 > 20
    error('Application pressure limit is 20 MPa.');
end

if inputs.P2 < 0.001
    error('Minimum supported outlet pressure is 0.001 MPa.');
end

if inputs.T1 < -50 || inputs.T1 > 650
    error('Inlet temperature must be -50 to 650 Celsius.');
end

if inputs.mdot <= 0 || inputs.mdot > 100
    error('Mass flow must be greater than 0 and at most 100 kg/s.');
end

if inputs.eta <= 0 || inputs.eta > 1
    error('Isentropic efficiency must be between 0 and 100%%.');
end

allowed = {'Water/Steam','Liquid Water','Air (ideal)', ...
    'Nitrogen','R134a','R245fa'};

if ~ismember(char(inputs.fluid),allowed)
    error('Please select a supported working fluid.');
end

end
